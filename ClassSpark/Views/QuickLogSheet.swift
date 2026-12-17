import SwiftUI

struct QuickLogSheet: View {
    let activities: [ClassroomActivity]
    let initialCategory: ActivityCategory?
    let onSelect: (ClassroomActivity) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: ActivityCategory?
    @State private var searchText = ""

    init(
        activities: [ClassroomActivity],
        initialCategory: ActivityCategory?,
        onSelect: @escaping (ClassroomActivity) -> Void
    ) {
        self.activities = activities
        self.initialCategory = initialCategory
        self.onSelect = onSelect
        _selectedCategory = State(initialValue: initialCategory)
    }

    private var filteredActivities: [ClassroomActivity] {
        let byCategory = selectedCategory == nil
            ? activities
            : activities.filter { $0.category == selectedCategory }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return byCategory }
        return byCategory.filter { item in
            item.title.localizedCaseInsensitiveContains(query) ||
            item.instructions.localizedCaseInsensitiveContains(query) ||
            (item.packName?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Category", selection: $selectedCategory) {
                        Text("All").tag(ActivityCategory?.none)
                        ForEach(ActivityCategory.allCases) { cat in
                            Text(cat.shortName).tag(ActivityCategory?.some(cat))
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                Section("Tap an Activity to Log It (\(filteredActivities.count))") {
                    if filteredActivities.isEmpty {
                        Text("No activities matched your search.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(filteredActivities) { item in
                            Button {
                                onSelect(item)
                                dismiss()
                            } label: {
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: item.category.iconName)
                                        .foregroundStyle(item.category.color)
                                        .frame(width: 24)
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
                                        }
                                        if let packName = item.packName, !packName.isEmpty {
                                            Text(packName)
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(.teal)
                                        }
                                        Text(item.instructions)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("Log a Spark")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search activities or packs…")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
