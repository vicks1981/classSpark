import SwiftUI
import UIKit

struct SparkPackImportSheet: View {
    let pack: SparkPack
    var onImported: ((SparkPackImportPlan) -> Void)? = nil

    @EnvironmentObject private var notifier: NotificationManager
    @Environment(\.dismiss) private var dismiss

    private var importPlan: SparkPackImportPlan {
        SparkPackCodec.makeImportPlan(pack: pack, existingActivities: notifier.allActivities)
    }

    private var duplicateSet: Set<String> {
        Set(importPlan.duplicateTitles.map { $0.lowercased() })
    }

    var body: some View {
        NavigationStack {
            List {
                // Pack Summary Header
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            Image(systemName: "shippingbox.fill")
                                .font(.title2)
                                .foregroundStyle(.teal)
                                .frame(width: 44, height: 44)
                                .background(Color.teal.opacity(0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            VStack(alignment: .leading, spacing: 3) {
                                Text(pack.name)
                                    .font(.headline)
                                if let description = pack.description, !description.isEmpty {
                                    Text(description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }

                        HStack(spacing: 8) {
                            if importPlan.addedCount > 0 {
                                Label(
                                    "\(importPlan.addedCount) new \(importPlan.addedCount == 1 ? "spark" : "sparks")",
                                    systemImage: "sparkles"
                                )
                                .font(.caption.bold())
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(Color.teal.opacity(0.15))
                                .foregroundStyle(.teal)
                                .clipShape(Capsule())
                            }

                            if importPlan.duplicateCount > 0 {
                                Label(
                                    "\(importPlan.duplicateCount) already in library",
                                    systemImage: "checkmark.circle"
                                )
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(Color(.tertiarySystemFill))
                                .foregroundStyle(.secondary)
                                .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                // Activities Preview
                Section("Included Activities (\(pack.activities.count))") {
                    ForEach(pack.activities) { item in
                        let isDuplicate = duplicateSet.contains(item.title.lowercased())
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: item.category.iconName)
                                .foregroundStyle(isDuplicate ? .secondary : item.category.color)
                                .frame(width: 22)
                                .padding(.top, 2)

                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(item.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(isDuplicate ? .secondary : .primary)
                                    Spacer()
                                    if isDuplicate {
                                        Text("Already added")
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(.secondary)
                                    } else {
                                        Text("\(item.durationMinutes) min")
                                            .font(.caption2.bold())
                                            .foregroundStyle(item.category.color)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(item.category.color.opacity(0.14))
                                            .clipShape(Capsule())
                                    }
                                }
                                Text(item.instructions)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .opacity(isDuplicate ? 0.65 : 1.0)
                    }
                }
            }
            .navigationTitle("Import Spark Pack")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(importPlan.addedCount > 0 ? "Import (\(importPlan.addedCount))" : "Done") {
                        let result = notifier.importPack(pack)
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        onImported?(result)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}
