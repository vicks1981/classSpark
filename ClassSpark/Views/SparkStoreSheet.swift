import SwiftUI
import UIKit

private enum StoreGradeFilter: Hashable, Identifiable {
    case myGrades
    case band(AgeBand)
    case all

    var id: String {
        switch self {
        case .myGrades: return "myGrades"
        case .band(let b): return b.rawValue
        case .all: return "all"
        }
    }

    var label: String {
        switch self {
        case .myGrades: return "My Grades"
        case .band(let b): return b.shortName
        case .all: return "All"
        }
    }
}

struct SparkStoreSheet: View {
    @EnvironmentObject private var notifier: NotificationManager
    @EnvironmentObject private var store: PackStoreManager
    @Environment(\.dismiss) private var dismiss

    @State private var selectedFilter: StoreGradeFilter = .myGrades
    @State private var purchasingProductID: String?

    private var activeBandsForFilter: Set<AgeBand> {
        switch selectedFilter {
        case .myGrades:
            return notifier.selectedAgeBands
        case .band(let band):
            return [band]
        case .all:
            return Set(AgeBand.allCases)
        }
    }

    private var filteredBundles: [GradeBundleDefinition] {
        StorePackCatalog.bundles.filter { activeBandsForFilter.contains($0.ageBand) }
    }

    private var filteredPacks: [StorePackDefinition] {
        StorePackCatalog.packs(for: activeBandsForFilter)
    }

    var body: some View {
        NavigationStack {
            List {
                // Header Value Proposition + Grade Filter
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            Image(systemName: "sparkles.rectangle.stack.fill")
                                .font(.title2)
                                .foregroundStyle(.teal)
                                .frame(width: 44, height: 44)
                                .background(Color.teal.opacity(0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Elementary Spark Packs")
                                    .font(.headline)
                                Text("One-time packs & grade bundles — no subscriptions, works 100% offline in your classroom.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                filterPill(.myGrades)
                                ForEach(AgeBand.allCases) { band in
                                    filterPill(.band(band))
                                }
                                filterPill(.all)
                            }
                        }
                    }
                    .padding(.vertical, 4)

                    if let status = store.statusMessage {
                        Label(status, systemImage: "info.circle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.teal)
                    }
                }

                // Grade-Band Bundles ($4.99)
                if !filteredBundles.isEmpty {
                    Section {
                        ForEach(filteredBundles) { bundle in
                            bundleRow(bundle)
                        }
                    } header: {
                        Text("Grade-Band Bundles (Save vs. Individual)")
                    }
                }

                // Individual Spark Packs ($0.99 & $1.99)
                Section {
                    ForEach(filteredPacks) { pack in
                        packRow(pack)
                    }
                } header: {
                    Text("Individual Spark Packs (\(filteredPacks.count))")
                } footer: {
                    Text("Tap \"Preview 3 Sparks\" on any pack to read sample prompts before unlocking. Purchases sync across your Apple devices via Restore Purchases.")
                }

                // Restore Purchases
                Section {
                    Button {
                        Task { await store.restorePurchases() }
                    } label: {
                        HStack {
                            Label("Restore Previous Purchases", systemImage: "arrow.clockwise.circle")
                            Spacer()
                            if store.isLoading && purchasingProductID == nil {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(store.isLoading)
                }
            }
            .navigationTitle("Spark Pack Store")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                if store.productsByID.isEmpty {
                    await store.loadProducts()
                }
            }
        }
    }

    private func filterPill(_ filter: StoreGradeFilter) -> some View {
        let isSelected = selectedFilter == filter
        return Button {
            selectedFilter = filter
        } label: {
            Text(filter.label)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(isSelected ? Color.teal : Color(.tertiarySystemFill))
                .foregroundStyle(isSelected ? .white : .secondary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func bundleRow(_ bundle: GradeBundleDefinition) -> some View {
        let isUnlocked = store.isBundleUnlocked(bundle)
        let price = store.displayPrice(for: bundle.productID, fallback: bundle.fallbackPrice)
        let isBuying = purchasingProductID == bundle.productID

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: bundle.ageBand.iconName)
                    .font(.title3)
                    .foregroundStyle(bundle.ageBand.color)
                    .frame(width: 36, height: 36)
                    .background(bundle.ageBand.color.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(bundle.name)
                            .font(.subheadline.bold())
                        Text("4 PACKS")
                            .font(.caption2.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(bundle.ageBand.color.opacity(0.16))
                            .foregroundStyle(bundle.ageBand.color)
                            .clipShape(Capsule())
                    }
                    Text(bundle.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                if isUnlocked {
                    Label("Bundle Unlocked", systemImage: "checkmark.seal.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(.green)
                } else {
                    Button {
                        Task {
                            purchasingProductID = bundle.productID
                            let ok = await store.purchase(productID: bundle.productID, displayName: bundle.name)
                            purchasingProductID = nil
                            if ok {
                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                            }
                        }
                    } label: {
                        HStack {
                            if isBuying {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Unlock Bundle · \(price)")
                                    .font(.subheadline.bold())
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(bundle.ageBand.color)
                    .disabled(store.isLoading)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func packRow(_ pack: StorePackDefinition) -> some View {
        let isUnlocked = store.isPackUnlocked(pack)
        let price = store.displayPrice(for: pack.productID, fallback: pack.fallbackPrice)
        let isBuying = purchasingProductID == pack.productID

        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: pack.iconName)
                    .font(.title3)
                    .foregroundStyle(pack.accentColor)
                    .frame(width: 34, height: 34)
                    .background(pack.accentColor.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 9))

                VStack(alignment: .leading, spacing: 3) {
                    Text(pack.name)
                        .font(.subheadline.weight(.semibold))
                    Text(pack.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 6) {
                        Text("\(pack.activities.count) sparks")
                            .font(.caption2.bold())
                            .foregroundStyle(.secondary)
                        Text("·")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                        Text(pack.isSeasonal ? "All Elementary" : pack.primaryAgeBand.shortName)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(pack.accentColor)
                    }
                }

                Spacer(minLength: 6)

                if isUnlocked {
                    Label("Owned", systemImage: "checkmark.circle.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(Color.green.opacity(0.12))
                        .clipShape(Capsule())
                } else {
                    Button {
                        Task {
                            purchasingProductID = pack.productID
                            let ok = await store.purchase(productID: pack.productID, displayName: pack.name)
                            purchasingProductID = nil
                            if ok {
                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                            }
                        }
                    } label: {
                        if isBuying {
                            ProgressView()
                                .frame(minWidth: 52)
                        } else {
                            Text(price)
                                .font(.caption.bold())
                                .monospacedDigit()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(pack.accentColor)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(store.isLoading)
                }
            }

            let shownSparks = isUnlocked ? pack.activities : Array(pack.activities.prefix(3))
            DisclosureGroup(isUnlocked ? "View All \(pack.activities.count) Sparks" : "Preview 3 Sparks") {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(shownSparks) { sample in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Image(systemName: sample.category.iconName)
                                    .font(.caption2)
                                    .foregroundStyle(sample.category.color)
                                Text(sample.title)
                                    .font(.caption.bold())
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text(sample.durationLabel)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Text(sample.instructions)
                                .font(.caption2)
                                .foregroundStyle(.secondary)

                            if isUnlocked {
                                HStack {
                                    Spacer()
                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        notifier.currentSpark = sample
                                        dismiss()
                                    } label: {
                                        Label("Call Out Now", systemImage: "sparkles")
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 9)
                                            .padding(.vertical, 4)
                                            .background(pack.accentColor.opacity(0.16))
                                            .foregroundStyle(pack.accentColor)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(8)
                        .background(Color(.tertiarySystemFill).opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.top, 4)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(pack.accentColor)
        }
        .padding(.vertical, 4)
    }
}
