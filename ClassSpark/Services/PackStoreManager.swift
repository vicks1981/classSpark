import Foundation
import StoreKit

/// Native StoreKit 2 manager for ClassSpark's individual Spark Packs ($0.99 / $1.99)
/// and Elementary Grade-Band Bundles ($4.99). No subscriptions or lifetime pass.
@MainActor
final class PackStoreManager: ObservableObject {
    static let shared = PackStoreManager()

    @Published private(set) var productsByID: [String: Product] = [:]
    @Published private(set) var purchasedProductIDs: Set<String> = []
    @Published private(set) var isLoading = false
    @Published var statusMessage: String?

    #if DEBUG
    @Published var debugUnlockAllPacks: Bool = UserDefaults.standard.bool(forKey: "ClassSpark.DebugUnlockAllPacks") {
        didSet {
            UserDefaults.standard.set(debugUnlockAllPacks, forKey: "ClassSpark.DebugUnlockAllPacks")
            onEntitlementsChanged?()
        }
    }
    #endif

    var onEntitlementsChanged: (() -> Void)?

    var unlockedStorePacks: [StorePackDefinition] {
        #if DEBUG
        let debugAll = debugUnlockAllPacks
        #else
        let debugAll = false
        #endif
        return PackEntitlementResolver.unlockedPacks(
            purchasedProductIDs: purchasedProductIDs,
            debugUnlockAll: debugAll
        )
    }

    var unlockedStoreActivities: [ClassroomActivity] {
        unlockedStorePacks.flatMap(\.activities)
    }

    private var updatesTask: Task<Void, Never>?

    private init() {
        updatesTask = listenForTransactions()
        Task {
            await loadProducts()
            await refreshEntitlements()
        }
    }

    deinit {
        updatesTask?.cancel()
    }

    func isPackUnlocked(_ pack: StorePackDefinition) -> Bool {
        #if DEBUG
        let debugAll = debugUnlockAllPacks
        #else
        let debugAll = false
        #endif
        return PackEntitlementResolver.isPackUnlocked(
            pack: pack,
            purchasedProductIDs: purchasedProductIDs,
            debugUnlockAll: debugAll
        )
    }

    func isBundleUnlocked(_ bundle: GradeBundleDefinition) -> Bool {
        #if DEBUG
        let debugAll = debugUnlockAllPacks
        #else
        let debugAll = false
        #endif
        return PackEntitlementResolver.isBundleUnlocked(
            bundle: bundle,
            purchasedProductIDs: purchasedProductIDs,
            debugUnlockAll: debugAll
        )
    }

    func displayPrice(for productID: String, fallback: String) -> String {
        productsByID[productID]?.displayPrice ?? fallback
    }

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let fetched = try await Product.products(for: StorePackCatalog.allProductIDs)
            var map: [String: Product] = [:]
            for product in fetched {
                map[product.id] = product
            }
            productsByID = map
        } catch {
            statusMessage = "Unable to load Spark Store right now."
        }
    }

    func purchase(productID: String, displayName: String) async -> Bool {
        isLoading = true
        statusMessage = nil
        defer { isLoading = false }

        var product = productsByID[productID]
        if product == nil {
            await loadProducts()
            product = productsByID[productID]
        }

        guard let product else {
            statusMessage = "This pack isn't available from the App Store yet."
            return false
        }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try verify(verification)
                await transaction.finish()
                await refreshEntitlements()
                statusMessage = "\(displayName) unlocked!"
                return true
            case .userCancelled:
                return false
            case .pending:
                statusMessage = "Purchase is pending approval."
                return false
            @unknown default:
                return false
            }
        } catch {
            statusMessage = "Purchase failed: \(error.localizedDescription)"
            return false
        }
    }

    func restorePurchases() async {
        isLoading = true
        statusMessage = nil
        defer { isLoading = false }

        do {
            try await AppStore.sync()
            await refreshEntitlements()
            statusMessage = unlockedStorePacks.isEmpty
                ? "No previous Spark Pack purchases found for this Apple Account."
                : "Restored \(unlockedStorePacks.count) Spark \(unlockedStorePacks.count == 1 ? "Pack" : "Packs")!"
        } catch {
            statusMessage = "Restore failed: \(error.localizedDescription)"
        }
    }

    func refreshEntitlements() async {
        var activeIDs: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if let transaction = try? verify(result),
               transaction.revocationDate == nil {
                activeIDs.insert(transaction.productID)
            }
        }
        purchasedProductIDs = activeIDs
        onEntitlementsChanged?()
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                if let transaction = try? await self.verify(result) {
                    await transaction.finish()
                    await self.refreshEntitlements()
                }
            }
        }
    }

    private func verify<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    enum StoreError: LocalizedError {
        case failedVerification

        var errorDescription: String? {
            "Transaction verification failed."
        }
    }
}
