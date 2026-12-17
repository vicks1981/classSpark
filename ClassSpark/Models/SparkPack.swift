import Foundation
import CoreTransferable
import UniformTypeIdentifiers

extension UTType {
    static let classSparkPack = UTType(exportedAs: "com.classspark.pack", conformingTo: .json)
}

/// Lazy `Transferable` wrapper for `ShareLink` so `.classspark` files are only encoded/written
/// when the teacher actually taps Share—never during SwiftUI view redraws or typing.
struct SparkPackTransferFile: Transferable {
    let packName: String
    let description: String?
    let activities: [ClassroomActivity]

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .classSparkPack) { item in
            let pack = SparkPackCodec.makeExportPack(
                name: item.packName,
                description: item.description,
                activities: item.activities
            )
            let data = try SparkPackCodec.encode(pack)
            let filename = SparkPackCodec.safeFilename(for: item.packName)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
            try data.write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }
}

struct SparkPackActivity: Codable, Equatable, Identifiable, Hashable {
    var title: String
    var category: ActivityCategory
    var durationMinutes: Int
    var instructions: String

    var id: String { title.lowercased() }

    init(
        title: String,
        category: ActivityCategory,
        durationMinutes: Int = 3,
        instructions: String
    ) {
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.category = category
        self.durationMinutes = max(1, min(15, durationMinutes))
        self.instructions = instructions.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func toClassroomActivity(packId: String, packName: String) -> ClassroomActivity {
        ClassroomActivity(
            id: "pack-\(packId)-\(UUID().uuidString)",
            title: title,
            category: category,
            durationMinutes: durationMinutes,
            instructions: instructions,
            isCustom: true,
            packId: packId,
            packName: packName
        )
    }
}

struct SparkPack: Codable, Equatable, Identifiable {
    var packId: String
    var name: String
    var description: String?
    var version: Int
    var ageBands: [AgeBand]?
    var activities: [SparkPackActivity]

    var id: String { packId }

    init(
        packId: String? = nil,
        name: String,
        description: String? = nil,
        version: Int = 1,
        ageBands: [AgeBand]? = nil,
        activities: [SparkPackActivity]
    ) {
        let cleanedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackName = cleanedName.isEmpty ? "Imported Spark Pack" : cleanedName
        let slug = (packId ?? fallbackName)
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        self.packId = slug.isEmpty ? "pack-\(UUID().uuidString.prefix(8))" : slug
        self.name = fallbackName
        self.description = description?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.version = max(1, version)
        self.ageBands = ageBands
        self.activities = activities
    }

    enum CodingKeys: String, CodingKey {
        case packId, name, description, version, ageBands, activities
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let rawName = try container.decode(String.self, forKey: .name)
        let rawPackId = try container.decodeIfPresent(String.self, forKey: .packId)
        let rawDesc = try container.decodeIfPresent(String.self, forKey: .description)
        let rawVersion = try container.decodeIfPresent(Int.self, forKey: .version) ?? 1
        let rawAgeBands = try container.decodeIfPresent([AgeBand].self, forKey: .ageBands)
        let rawActivities = try container.decode([SparkPackActivity].self, forKey: .activities)
        self.init(
            packId: rawPackId,
            name: rawName,
            description: rawDesc,
            version: rawVersion,
            ageBands: rawAgeBands,
            activities: rawActivities
        )
    }
}

struct InstalledPackSummary: Equatable, Identifiable {
    let packId: String
    let name: String
    let activities: [ClassroomActivity]

    var id: String { packId }
}

struct SparkPackImportPlan: Equatable {
    let pack: SparkPack
    let newActivities: [ClassroomActivity]
    let duplicateTitles: [String]

    var addedCount: Int { newActivities.count }
    var duplicateCount: Int { duplicateTitles.count }
}

enum SparkPackError: LocalizedError, Equatable {
    case emptyPack
    case invalidFormat

    var errorDescription: String? {
        switch self {
        case .emptyPack:
            return "This Spark Pack didn't contain any valid activities."
        case .invalidFormat:
            return "Couldn't read this file as a ClassSpark Pack. Make sure it's a valid .classspark or .json pack file."
        }
    }
}

enum SparkPackCodec {
    /// Decodes either a full `SparkPack` JSON object or a bare JSON array of `SparkPackActivity` items.
    static func decode(from data: Data, fallbackName: String = "Shared Spark Pack") throws -> SparkPack {
        let decoder = JSONDecoder()
        if let pack = try? decoder.decode(SparkPack.self, from: data) {
            let valid = sanitizeActivities(pack.activities)
            guard !valid.isEmpty else { throw SparkPackError.emptyPack }
            return SparkPack(
                packId: pack.packId,
                name: pack.name,
                description: pack.description,
                version: pack.version,
                activities: valid
            )
        }

        if let bareList = try? decoder.decode([SparkPackActivity].self, from: data) {
            let valid = sanitizeActivities(bareList)
            guard !valid.isEmpty else { throw SparkPackError.emptyPack }
            return SparkPack(name: fallbackName, activities: valid)
        }

        throw SparkPackError.invalidFormat
    }

    static func encode(_ pack: SparkPack) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(pack)
    }

    /// Builds a deduplicated import plan against existing built-in + custom activities.
    static func makeImportPlan(
        pack: SparkPack,
        existingActivities: [ClassroomActivity]
    ) -> SparkPackImportPlan {
        var seenTitles = Set(existingActivities.map { $0.title.lowercased() })
        var newActivities: [ClassroomActivity] = []
        var duplicates: [String] = []

        for item in pack.activities {
            let key = item.title.lowercased()
            guard !key.isEmpty, !item.instructions.isEmpty else { continue }
            if seenTitles.contains(key) {
                duplicates.append(item.title)
            } else {
                seenTitles.insert(key)
                newActivities.append(item.toClassroomActivity(packId: pack.packId, packName: pack.name))
            }
        }

        return SparkPackImportPlan(
            pack: pack,
            newActivities: newActivities,
            duplicateTitles: duplicates
        )
    }

    /// Exports only non-purchased (user-created or custom) activities so StoreKit-purchased packs remain protected.
    static func makeExportPack(
        name: String,
        description: String? = nil,
        activities: [ClassroomActivity]
    ) -> SparkPack {
        let exportable = activities.filter { !$0.isPurchasedStoreActivity }
        let items = exportable.map {
            SparkPackActivity(
                title: $0.title,
                category: $0.category,
                durationMinutes: $0.durationMinutes,
                instructions: $0.instructions
            )
        }
        return SparkPack(name: name, description: description, version: 1, activities: items)
    }

    static func safeFilename(for packName: String) -> String {
        let cleaned = packName
            .replacingOccurrences(of: "[^A-Za-z0-9]+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return "\(cleaned.isEmpty ? "ClassSpark-Pack" : cleaned).classspark"
    }

    private static func sanitizeActivities(_ items: [SparkPackActivity]) -> [SparkPackActivity] {
        items.compactMap { item in
            let title = item.title.trimmingCharacters(in: .whitespacesAndNewlines)
            let instructions = item.instructions.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !title.isEmpty, !instructions.isEmpty else { return nil }
            return SparkPackActivity(
                title: title,
                category: item.category,
                durationMinutes: item.durationMinutes,
                instructions: instructions
            )
        }
    }
}
