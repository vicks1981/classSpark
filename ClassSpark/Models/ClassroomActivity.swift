import Foundation
import SwiftUI

enum ActivityCategory: String, CaseIterable, Codable, Identifiable, Hashable {
    case teamwork
    case movement
    case creative

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .teamwork: return "Teamwork & Kindness"
        case .movement: return "Movement & Brain Breaks"
        case .creative: return "Creative & Storytelling"
        }
    }

    var shortName: String {
        switch self {
        case .teamwork: return "Teamwork"
        case .movement: return "Movement"
        case .creative: return "Creative"
        }
    }

    var iconName: String {
        switch self {
        case .teamwork: return "hands.sparkles.fill"
        case .movement: return "figure.run"
        case .creative: return "paintbrush.pointed.fill"
        }
    }

    var color: Color {
        switch self {
        case .teamwork: return .teal
        case .movement: return .orange
        case .creative: return .purple
        }
    }
}

struct ClassroomActivity: Codable, Equatable, Identifiable, Hashable {
    var id: String
    var title: String
    var category: ActivityCategory
    var durationMinutes: Int
    var instructions: String
    var isCustom: Bool
    var packId: String?
    var packName: String?
    var ageBands: [AgeBand]?
    var storeProductID: String?

    init(
        id: String = UUID().uuidString,
        title: String,
        category: ActivityCategory,
        durationMinutes: Int = 3,
        instructions: String,
        isCustom: Bool = false,
        packId: String? = nil,
        packName: String? = nil,
        ageBands: [AgeBand]? = nil,
        storeProductID: String? = nil
    ) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.category = category
        self.durationMinutes = max(1, min(15, durationMinutes))
        self.instructions = instructions.trimmingCharacters(in: .whitespacesAndNewlines)
        self.isCustom = isCustom
        self.packId = packId
        self.packName = packName
        self.ageBands = ageBands
        self.storeProductID = storeProductID
    }

    var durationLabel: String {
        "\(durationMinutes) min"
    }

    /// Defaults to Grades 1–2 for legacy v1.0 saved items that did not store `ageBands`.
    var effectiveAgeBands: [AgeBand] {
        guard let ageBands, !ageBands.isEmpty else {
            return [.earlyElementary]
        }
        return ageBands
    }

    var isPurchasedStoreActivity: Bool {
        storeProductID != nil
    }

    func matches(ageBands selected: Set<AgeBand>) -> Bool {
        guard !selected.isEmpty else { return true }
        // User-created & AirDrop-imported custom sparks without explicit band filters are always shown.
        if isCustom && storeProductID == nil && (ageBands == nil || ageBands?.isEmpty == true) {
            return true
        }
        return effectiveAgeBands.contains(where: { selected.contains($0) })
    }
}
