import Foundation
import StoreKit
import os

enum SubscriptionProduct: String, CaseIterable {
    case monthly = "com.foldz.monthly"
    case yearly = "com.foldz.yearly"
    case lifetime = "com.foldz.lifetime"

    var displayName: String {
        switch self {
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        case .lifetime: return "Lifetime"
        }
    }

    var sortOrder: Int {
        switch self {
        case .yearly: return 0
        case .monthly: return 1
        case .lifetime: return 2
        }
    }
}

enum RestoreOutcome: Equatable {
    case restored
    case nothingToRestore
    case failed(String)
}

struct EntitlementSnapshot: Equatable {
    let productID: String
    let productType: Product.ProductType
    let revocationDate: Date?
}

@MainActor
class StoreManager: ObservableObject {
    @Published var products: [Product] = []
    @Published var hasAttemptedProductLoad: Bool = false
    @Published var isPremium: Bool = false
    @Published var purchaseInProgress: Bool = false
    @Published var errorMessage: String?
    @Published var lastRestoreOutcome: RestoreOutcome?

    private var transactionListener: Task<Void, Error>?
    private let productIds: Set<String> = Set(SubscriptionProduct.allCases.map(\.rawValue))
    private let legacyProductIds: Set<String> = [
        "com.foldz.app.premium.monthly",
        "com.foldz.app.premium.yearly"
    ]
    private let syncAppStore: () async throws -> Void
    private let entitlementSource: () async -> [EntitlementSnapshot]
    private let logger = Logger(subsystem: "com.foldz.app", category: "StoreKit")

    init(
        syncAppStore: @escaping () async throws -> Void = { try await AppStore.sync() },
        entitlementSource: @escaping () async -> [EntitlementSnapshot] = {
            await StoreManager.fetchCurrentEntitlements()
        },
        autoLoad: Bool = true
    ) {
        self.syncAppStore = syncAppStore
        self.entitlementSource = entitlementSource

        if autoLoad {
            Task {
                await loadProducts()
                await updateSubscriptionStatus()
            }
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Load Products

    func loadProducts() async {
        let requestedIds = productIds.sorted()
        logger.info("Loading StoreKit products. requested_ids=\(requestedIds.joined(separator: ","), privacy: .public)")

        defer {
            hasAttemptedProductLoad = true
        }

        do {
            let storeProducts = try await Product.products(for: productIds)
            let fetchedIds = storeProducts.map(\.id).sorted()
            logger.info("Loaded StoreKit products. count=\(storeProducts.count) fetched_ids=\(fetchedIds.joined(separator: ","), privacy: .public)")

            products = storeProducts.sorted { lhs, rhs in
                let lhsOrder = SubscriptionProduct(rawValue: lhs.id)?.sortOrder ?? Int.max
                let rhsOrder = SubscriptionProduct(rawValue: rhs.id)?.sortOrder ?? Int.max
                if lhsOrder == rhsOrder {
                    return lhs.price < rhs.price
                }
                return lhsOrder < rhsOrder
            }

            if products.isEmpty {
                errorMessage = "Products unavailable. Please try again later."
            }
        } catch {
            errorMessage = "Failed to load subscription options."
            logger.error("StoreKit product load failed. error=\(error.localizedDescription, privacy: .public)")
            print("StoreKit product load error: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase(_ product: Product) async {
        purchaseInProgress = true
        errorMessage = nil

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                let transaction = try Self.checkVerified(verification)
                await transaction.finish()
                await updateSubscriptionStatus()

            case .userCancelled:
                break

            case .pending:
                errorMessage = "Purchase is pending approval."

            @unknown default:
                break
            }
        } catch {
            errorMessage = "Purchase failed. Please try again."
            print("Purchase error: \(error)")
        }

        purchaseInProgress = false
    }

    // MARK: - Restore Purchases

    @discardableResult
    func restorePurchases() async -> RestoreOutcome {
        let hadPremiumBeforeRestore = isPremium
        do {
            try await syncAppStore()
            let hasPremiumAfterRestore = await refreshSubscriptionStatus()

            let outcome: RestoreOutcome = hasPremiumAfterRestore || hadPremiumBeforeRestore
                ? .restored
                : .nothingToRestore
            lastRestoreOutcome = outcome

            switch outcome {
            case .restored:
                errorMessage = nil
            case .nothingToRestore:
                errorMessage = "No active purchases found for this Apple Account."
            case .failed:
                break
            }

            return outcome
        } catch {
            let message = "Restore failed. Please try again."
            errorMessage = message
            let outcome = RestoreOutcome.failed(message)
            lastRestoreOutcome = outcome
            print("Restore error: \(error)")
            return outcome
        }
    }

    // MARK: - Transaction Listener

    func listenForTransactions() async {
        for await result in StoreKit.Transaction.updates {
            do {
                let transaction = try Self.checkVerified(result)
                await transaction.finish()
                await updateSubscriptionStatus()
            } catch {
                print("Transaction verification failed: \(error)")
            }
        }
    }

    // MARK: - Subscription Status

    func updateSubscriptionStatus() async {
        _ = await refreshSubscriptionStatus()
    }

    private func refreshSubscriptionStatus() async -> Bool {
        let entitlements = await entitlementSource()

        #if DEBUG
        print("Entitlements fetched: \(entitlements.map(\.productID))")
        #endif

        let hasActiveSubscription = entitlements.contains { entitlement in
            (entitlement.productType == .autoRenewable || entitlement.productType == .nonConsumable) &&
            entitlement.revocationDate == nil &&
            isKnownSubscriptionProduct(id: entitlement.productID)
        }

        isPremium = hasActiveSubscription
        #if DEBUG
        print("Premium status updated: \(hasActiveSubscription)")
        #endif
        return hasActiveSubscription
    }

    func isKnownSubscriptionProduct(id: String) -> Bool {
        productIds.contains(id) || legacyProductIds.contains(id)
    }

    private static func fetchCurrentEntitlements() async -> [EntitlementSnapshot] {
        var snapshots: [EntitlementSnapshot] = []

        for await result in StoreKit.Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                snapshots.append(
                    EntitlementSnapshot(
                        productID: transaction.productID,
                        productType: transaction.productType,
                        revocationDate: transaction.revocationDate
                    )
                )
            } catch {
                print("Entitlement verification failed: \(error)")
            }
        }

        return snapshots
    }

    // MARK: - Helpers

    private static func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let value):
            return value
        case .unverified(_, let error):
            throw error
        }
    }

    var monthlyProduct: Product? {
        products.first { $0.id == SubscriptionProduct.monthly.rawValue }
    }

    var yearlyProduct: Product? {
        products.first { $0.id == SubscriptionProduct.yearly.rawValue }
    }

    var lifetimeProduct: Product? {
        products.first { $0.id == SubscriptionProduct.lifetime.rawValue }
    }

    func displayBillingPeriod(for productId: String) -> String? {
        guard let subscription = SubscriptionProduct(rawValue: productId) else {
            return nil
        }
        switch subscription {
        case .monthly:
            return "month"
        case .yearly:
            return "year"
        case .lifetime:
            return nil
        }
    }
}
