import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct ActivityLibrarySheet: View {
    @EnvironmentObject private var notifier: NotificationManager
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var selectedCategory: ActivityCategory = .teamwork
    @State private var durationMinutes = 3
    @State private var instructions = ""
    @State private var filterCategory: ActivityCategory? = nil

    @State private var showingFileImporter = false
    @State private var previewPack: SparkPack?
    @State private var localImportError: String?
    @State private var importBannerMessage: String?

    private var displayedBuiltIns: [ClassroomActivity] {
        let builtIns = notifier.allActivities.filter { !$0.isCustom }
        guard let filterCategory else { return builtIns }
        return builtIns.filter { $0.category == filterCategory }
    }

    private var canAddCustom: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !instructions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var shareableCustomPackURL: URL? {
        guard !notifier.standaloneCustomActivities.isEmpty else { return nil }
        return notifier.exportPackFileURL(
            name: "My Classroom Sparks",
            description: "Custom first-grade activities shared from ClassSpark.",
            activities: notifier.standaloneCustomActivities
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                // Import & Share Spark Packs (AirDrop / Messages / Files / Clipboard)
                Section {
                    if let banner = importBannerMessage {
                        Label(banner, systemImage: "checkmark.circle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.green)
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

                    if let exportURL = shareableCustomPackURL {
                        ShareLink(
                            item: exportURL,
                            subject: Text("ClassSpark Pack"),
                            message: Text("Tap this .classspark file to import my custom classroom activities into ClassSpark!")
                        ) {
                            Label(
                                "Share My Custom Sparks (\(notifier.standaloneCustomActivities.count))",
                                systemImage: "square.and.arrow.up"
                            )
                        }
                    }
                } header: {
                    Text("Spark Packs (AirDrop, Text & Files)")
                } footer: {
                    Text("You can also tap any .classspark file received via AirDrop or Messages to import it directly.")
                }

                // Installed Spark Packs (Pack-level toggle, share, swipe-to-delete)
                if !notifier.installedPacks.isEmpty {
                    Section {
                        ForEach(notifier.installedPacks) { pack in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 10) {
                                    Toggle(isOn: Binding(
                                        get: { notifier.isPackEnabled(pack.packId) },
                                        set: { _ in notifier.togglePack(pack.packId) }
                                    )) {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(pack.name)
                                                .font(.subheadline.weight(.semibold))
                                            Text("\(pack.activities.count) \(pack.activities.count == 1 ? "spark" : "sparks")")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    .tint(.teal)

                                    if let packURL = notifier.exportPackFileURL(name: pack.name, activities: pack.activities) {
                                        ShareLink(item: packURL) {
                                            Image(systemName: "square.and.arrow.up")
                                                .font(.subheadline)
                                                .foregroundStyle(.teal)
                                                .padding(6)
                                                .background(Color.teal.opacity(0.12))
                                                .clipShape(Circle())
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel("Share \(pack.name)")
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .onDelete { offsets in
                            for idx in offsets {
                                notifier.deletePack(packId: notifier.installedPacks[idx].packId)
                            }
                        }
                    } header: {
                        Text("Installed Spark Packs (\(notifier.installedPacks.count))")
                    } footer: {
                        Text("Toggle a pack on or off anytime (great for seasonal or rainy-day packs), or swipe left to remove it.")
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

                // Filter bar
                Section {
                    Picker("Filter", selection: $filterCategory) {
                        Text("All Built-In (\(ActivityCatalog.builtIn.count))").tag(ActivityCategory?.none)
                        ForEach(ActivityCategory.allCases) { category in
                            Text(category.shortName).tag(ActivityCategory?.some(category))
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Full Built-In Library (toggleable)
                Section("Built-In First-Grade Sparks") {
                    ForEach(displayedBuiltIns) { item in
                        activityRow(item)
                    }
                }
            }
            .navigationTitle("Activity Library")
            .navigationBarTitleDisplayMode(.inline)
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

    private func activityRow(_ item: ClassroomActivity) -> some View {
        let isEnabled = notifier.isActivityEnabled(item)
        let isLastActive = isEnabled && notifier.activeActivities.count == 1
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
