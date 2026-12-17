import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct ActivityLibrarySheet: View {
    @EnvironmentObject private var notifier: NotificationManager
    @EnvironmentObject private var store: PackStoreManager
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var selectedCategory: ActivityCategory = .teamwork
    @State private var durationMinutes = 3
    @State private var instructions = ""
    @State private var filterCategory: ActivityCategory? = nil
    @State private var searchText = ""

    @State private var showingFileImporter = false
    @State private var showingStore = false
    @State private var previewPack: SparkPack?
    @State private var localImportError: String?
    @State private var importBannerMessage: String?

    private var trimmedSearch: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var searchResults: [ClassroomActivity] {
        guard !trimmedSearch.isEmpty else { return [] }
        return notifier.allActivities.filter { item in
            item.title.localizedCaseInsensitiveContains(trimmedSearch) ||
            item.instructions.localizedCaseInsensitiveContains(trimmedSearch) ||
            (item.packName?.localizedCaseInsensitiveContains(trimmedSearch) ?? false)
        }
    }

    private var displayedBuiltIns: [ClassroomActivity] {
        let builtIns = notifier.starterActivitiesForSelectedGrades
        guard let filterCategory else { return builtIns }
        return builtIns.filter { $0.category == filterCategory }
    }

    private var canAddCustom: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !instructions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var exportableStandaloneCustom: [ClassroomActivity] {
        notifier.standaloneCustomActivities.filter { !$0.isPurchasedStoreActivity }
    }

    var body: some View {
        NavigationStack {
            Form {
                if !trimmedSearch.isEmpty {
                    Section("Matching Sparks (\(searchResults.count))") {
                        if searchResults.isEmpty {
                            Text("No sparks matched \"\(trimmedSearch)\".")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(searchResults) { item in
                                searchableActivityRow(item)
                            }
                        }
                    }
                } else {
                    // Spark Packs Store + Offline Import & Lazy Share
                    Section {
                        if let banner = importBannerMessage {
                            Label(banner, systemImage: "checkmark.circle.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.green)
                        }

                        Button {
                            showingStore = true
                        } label: {
                            HStack {
                                Label("Browse Spark Pack Store", systemImage: "bag.badge.plus")
                                    .foregroundStyle(.teal)
                                Spacer()
                                Text("\(store.unlockedStorePacks.count)/\(StorePackCatalog.allPacks.count)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Button {
                            showingFileImporter = true
                        } label: {
                            Label("Import Pack File (.classspark / .json)", systemImage: "square.and.arrow.down")
                        }

                        Button {
                            importFromClipboard()
                        } label: {
                            Label("Import Pack from Clipboard", systemImage: "doc.on.clipboard")
                        }

                        if !exportableStandaloneCustom.isEmpty {
                            ShareLink(
                                item: SparkPackTransferFile(
                                    packName: "My Classroom Sparks",
                                    description: "Custom elementary activities shared from ClassSpark.",
                                    activities: exportableStandaloneCustom
                                ),
                                preview: SharePreview("My Classroom Sparks.classspark")
                            ) {
                                Label(
                                    "Share My Custom Sparks (\(exportableStandaloneCustom.count))",
                                    systemImage: "square.and.arrow.up"
                                )
                            }
                        }
                    } header: {
                        Text("Spark Packs (Store, AirDrop & Files)")
                    } footer: {
                        Text("Get themed packs from the Store, or tap any custom .classspark file received via AirDrop or Messages to import it.")
                    }

                    // Unlocked StoreKit Packs (Clean full-row NavigationLink + Active/Paused pill + swipe toggle)
                    if !store.unlockedStorePacks.isEmpty {
                        Section {
                            ForEach(store.unlockedStorePacks) { pack in
                                let isPackOn = notifier.isPackEnabled(pack.packId)
                                NavigationLink {
                                    PackDetailView(
                                        packId: pack.packId,
                                        title: pack.name,
                                        subtitle: pack.subtitle,
                                        iconName: pack.iconName,
                                        accentColor: pack.accentColor,
                                        activities: pack.activities,
                                        allowExportShare: false,
                                        onCallOutNow: { dismiss() }
                                    )
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: pack.iconName)
                                            .foregroundStyle(isPackOn ? pack.accentColor : .secondary)
                                            .frame(width: 24)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(pack.name)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(.primary)
                                            Text("\(pack.activities.count) sparks · \(pack.isSeasonal ? "All Elementary" : pack.primaryAgeBand.shortName)")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer(minLength: 6)
                                        packStatusBadge(isOn: isPackOn, color: pack.accentColor)
                                    }
                                    .padding(.vertical, 2)
                                }
                                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                    Button {
                                        notifier.togglePack(pack.packId)
                                    } label: {
                                        Label(isPackOn ? "Pause" : "Enable", systemImage: isPackOn ? "pause.circle" : "play.circle")
                                    }
                                    .tint(isPackOn ? .orange : pack.accentColor)
                                }
                            }
                        } header: {
                            Text("Unlocked Store Packs (\(store.unlockedStorePacks.count))")
                        } footer: {
                            Text("Tap a pack to view all its sparks, toggle it on/off, or call one out immediately. Swipe right for a quick pause/enable.")
                        }
                    }

                    // Imported Custom Spark Packs (Clean NavigationLink + swipe toggle + swipe delete + lazy share in detail)
                    if !notifier.installedPacks.isEmpty {
                        Section {
                            ForEach(notifier.installedPacks) { pack in
                                let isPackOn = notifier.isPackEnabled(pack.packId)
                                NavigationLink {
                                    PackDetailView(
                                        packId: pack.packId,
                                        title: pack.name,
                                        subtitle: "Imported custom pack",
                                        iconName: "shippingbox.fill",
                                        accentColor: .teal,
                                        activities: pack.activities,
                                        allowExportShare: true,
                                        onCallOutNow: { dismiss() }
                                    )
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: "shippingbox.fill")
                                            .foregroundStyle(isPackOn ? .teal : .secondary)
                                            .frame(width: 24)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(pack.name)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(.primary)
                                            Text("\(pack.activities.count) \(pack.activities.count == 1 ? "spark" : "sparks")")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer(minLength: 6)
                                        packStatusBadge(isOn: isPackOn, color: .teal)
                                    }
                                    .padding(.vertical, 2)
                                }
                                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                    Button {
                                        notifier.togglePack(pack.packId)
                                    } label: {
                                        Label(isPackOn ? "Pause" : "Enable", systemImage: isPackOn ? "pause.circle" : "play.circle")
                                    }
                                    .tint(isPackOn ? .orange : .teal)
                                }
                            }
                            .onDelete { offsets in
                                for idx in offsets {
                                    notifier.deletePack(packId: notifier.installedPacks[idx].packId)
                                }
                            }
                        } header: {
                            Text("Imported Custom Packs (\(notifier.installedPacks.count))")
                        } footer: {
                            Text("Tap a pack to view sparks, toggle, or share with teachers. Swipe left to remove or right to pause.")
                        }
                    }

                    // Add Custom Classroom Spark
                    Section("Add Your Own Classroom Spark") {
                        TextField("Title (e.g., Sight Word Relay)", text: $title)

                        Picker("Category", selection: $selectedCategory) {
                            ForEach(ActivityCategory.allCases) { category in
                                Label(category.shortName, systemImage: category.iconName).tag(category)
                            }
                        }

                        Stepper("Duration: \(durationMinutes) min", value: $durationMinutes, in: 1...15)

                        TextField("Teacher call-out instructions…", text: $instructions, axis: .vertical)
                            .lineLimit(2...4)

                        Button {
                            let newActivity = ClassroomActivity(
                                title: title,
                                category: selectedCategory,
                                durationMinutes: durationMinutes,
                                instructions: instructions,
                                isCustom: true
                            )
                            notifier.addCustomActivity(newActivity)
                            title = ""
                            instructions = ""
                            durationMinutes = 3
                        } label: {
                            Label("Add Custom Spark", systemImage: "plus.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(selectedCategory.color)
                        .disabled(!canAddCustom)
                    }

                    // Standalone Custom Sparks (deletable)
                    if !notifier.standaloneCustomActivities.isEmpty {
                        Section("Your Custom Sparks (\(notifier.standaloneCustomActivities.count))") {
                            ForEach(notifier.standaloneCustomActivities) { item in
                                activityRow(item)
                            }
                            .onDelete { offsets in
                                for idx in offsets {
                                    notifier.deleteCustomActivity(id: notifier.standaloneCustomActivities[idx].id)
                                }
                            }
                        }
                    }

                    // Filter bar for Starter Sparks
                    Section {
                        Picker("Filter", selection: $filterCategory) {
                            Text("All (\(notifier.starterActivitiesForSelectedGrades.count))").tag(ActivityCategory?.none)
                            ForEach(ActivityCategory.allCases) { category in
                                Text(category.shortName).tag(ActivityCategory?.some(category))
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    // Built-In Starter Library for selected grade band(s)
                    Section("Starter Sparks · \(notifier.selectedAgeBandsLabel)") {
                        ForEach(displayedBuiltIns) { item in
                            activityRow(item)
                        }
                    }
                }
            }
            .navigationTitle("Activity Library")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search sparks or packs…")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .fileImporter(
                isPresented: $showingFileImporter,
                allowedContentTypes: [.classSparkPack, .json],
                allowsMultipleSelection: false
            ) { result in
                handleFileSelection(result)
            }
            .sheet(isPresented: $showingStore) {
                SparkStoreSheet()
            }
            .sheet(item: $previewPack) { pack in
                SparkPackImportSheet(pack: pack) { plan in
                    withAnimation {
                        if plan.addedCount > 0 {
                            importBannerMessage = "Imported \(plan.addedCount) new \(plan.addedCount == 1 ? "spark" : "sparks") from \"\(plan.pack.name)\"!"
                        } else {
                            importBannerMessage = "\"\(plan.pack.name)\" is already in your library."
                        }
                    }
                }
                .environmentObject(notifier)
            }
            .alert(
                "Couldn't Import Spark Pack",
                isPresented: Binding(
                    get: { localImportError != nil },
                    set: { if !$0 { localImportError = nil } }
                )
            ) {
                Button("OK", role: .cancel) { localImportError = nil }
            } message: {
                Text(localImportError ?? "")
            }
        }
    }

    private func packStatusBadge(isOn: Bool, color: Color) -> some View {
        Text(isOn ? "Active" : "Paused")
            .font(.caption2.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(isOn ? color.opacity(0.15) : Color(.tertiarySystemFill))
            .foregroundStyle(isOn ? color : .secondary)
            .clipShape(Capsule())
    }

    private func handleFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            let accessed = url.startAccessingSecurityScopedResource()
            defer {
                if accessed { url.stopAccessingSecurityScopedResource() }
            }
            do {
                let data = try Data(contentsOf: url)
                let fallbackName = url.deletingPathExtension().lastPathComponent
                    .replacingOccurrences(of: "-", with: " ")
                    .replacingOccurrences(of: "_", with: " ")
                previewPack = try SparkPackCodec.decode(from: data, fallbackName: fallbackName)
            } catch let err as SparkPackError {
                localImportError = err.localizedDescription
            } catch {
                localImportError = "Could not open that file: \(error.localizedDescription)"
            }
        case .failure(let error):
            localImportError = "Could not open file picker: \(error.localizedDescription)"
        }
    }

    private func importFromClipboard() {
        guard let text = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty,
              let data = text.data(using: .utf8) else {
            localImportError = "Your clipboard is empty. Copy a Spark Pack JSON first, then try again."
            return
        }
        do {
            previewPack = try SparkPackCodec.decode(from: data, fallbackName: "Pasted Spark Pack")
        } catch let err as SparkPackError {
            localImportError = err.localizedDescription
        } catch {
            localImportError = SparkPackError.invalidFormat.localizedDescription
        }
    }

    private func searchableActivityRow(_ item: ClassroomActivity) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            activityRow(item)
            HStack {
                if let packName = item.packName, !packName.isEmpty {
                    Label(packName, systemImage: item.isPurchasedStoreActivity ? "sparkles.rectangle.stack.fill" : "shippingbox.fill")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                } else {
                    Label(item.category.shortName, systemImage: item.category.iconName)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(item.category.color)
                }
                Spacer()
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    notifier.currentSpark = item
                    dismiss()
                } label: {
                    Label("Call Out Now", systemImage: "sparkles")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(item.category.color.opacity(0.14))
                        .foregroundStyle(item.category.color)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.leading, 32)
        }
        .padding(.vertical, 2)
    }

    private func activityRow(_ item: ClassroomActivity) -> some View {
        let isEnabled = notifier.isActivityEnabled(item)
        let isLastActive = isEnabled && notifier.activeActivities.count == 1
        let pausedReason = notifier.inactiveParentReason(for: item)
        return Button {
            notifier.toggleActivity(item)
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: isEnabled ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isEnabled ? item.category.color : .secondary)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(item.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                        Spacer()
                        if let pausedReason {
                            Text(pausedReason)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.orange)
                        }
                        Text(item.durationLabel)
                            .font(.caption2.bold())
                            .foregroundStyle(item.category.color)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(item.category.color.opacity(0.14))
                            .clipShape(Capsule())
                    }
                    Text(item.instructions)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isLastActive)
        .opacity(isLastActive ? 0.6 : 1.0)
    }
}

private struct PackDetailView: View {
    let packId: String
    let title: String
    let subtitle: String
    let iconName: String
    let accentColor: Color
    let activities: [ClassroomActivity]
    let allowExportShare: Bool
    let onCallOutNow: () -> Void

    @EnvironmentObject private var notifier: NotificationManager

    private var shareableActivities: [ClassroomActivity] {
        activities.filter { !$0.isPurchasedStoreActivity }
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    Image(systemName: iconName)
                        .font(.title2)
                        .foregroundStyle(accentColor)
                        .frame(width: 42, height: 42)
                        .background(accentColor.opacity(0.14))
                        .clipShape(RoundedRectangle(cornerRadius: 11))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .font(.headline)
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)

                Toggle("Include Pack in Hourly Prompts", isOn: Binding(
                    get: { notifier.isPackEnabled(packId) },
                    set: { _ in notifier.togglePack(packId) }
                ))
                .tint(accentColor)
            }

            Section("Sparks in This Pack (\(activities.count))") {
                ForEach(activities) { item in
                    let isEnabled = notifier.isActivityEnabled(item)
                    let isLastActive = isEnabled && notifier.activeActivities.count == 1
                    let pausedReason = notifier.inactiveParentReason(for: item)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top, spacing: 10) {
                            Button {
                                notifier.toggleActivity(item)
                            } label: {
                                Image(systemName: isEnabled ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(isEnabled ? item.category.color : .secondary)
                                    .padding(.top, 1)
                            }
                            .buttonStyle(.plain)
                            .disabled(isLastActive)
                            .opacity(isLastActive ? 0.5 : 1.0)

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(item.title)
                                        .font(.subheadline.weight(.semibold))
                                    Spacer()
                                    if let pausedReason {
                                        Text(pausedReason)
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(.orange)
                                    }
                                    Label(item.durationLabel, systemImage: "timer")
                                        .font(.caption2.bold())
                                        .foregroundStyle(item.category.color)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(item.category.color.opacity(0.14))
                                        .clipShape(Capsule())
                                }

                                Text(item.instructions)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }

                        HStack {
                            Label(item.category.shortName, systemImage: item.category.iconName)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(item.category.color)

                            Spacer()

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                notifier.currentSpark = item
                                onCallOutNow()
                            } label: {
                                Label("Call Out Now", systemImage: "sparkles")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(accentColor.opacity(0.14))
                                    .foregroundStyle(accentColor)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if allowExportShare && !shareableActivities.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(
                        item: SparkPackTransferFile(
                            packName: title,
                            description: subtitle,
                            activities: shareableActivities
                        ),
                        preview: SharePreview("\(title).classspark")
                    ) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel("Share \(title)")
                }
            }
        }
    }
}
