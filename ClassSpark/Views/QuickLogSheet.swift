import SwiftUI

struct QuickLogSheet: View {
    let activities: [ClassroomActivity]
    let initialCategory: ActivityCategory?
    let onSelect: (ClassroomActivity) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: ActivityCategory?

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
        guard let selectedCategory else { return activities }
        return activities.filter { $0.category == selectedCategory }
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

                Section("Tap an Activity to Log It") {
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
            .navigationTitle("Log a Spark")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
