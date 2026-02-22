import Foundation
import StoreKit

enum SubscriptionProduct: String, CaseIterable {
    case monthly = "com.foldz.app.premium.monthly"
    case yearly = "com.foldz.app.premium.yearly"

    var displayName: String {
        switch self {
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        }
    }

    var sortOrder: Int {
        switch self {
        case .monthly: return 0
        case .yearly: return 1
        }
    }
}

@MainActor
class StoreManager: ObservableObject {
    @Published var products: [Product] = []
    @Published var isPremium: Bool = false
    @Published var purchaseInProgress: Bool = false
    @Published var errorMessage: String?

    private var transactionListener: Task<Void, Error>?
    private let productIds: Set<String> = Set(SubscriptionProduct.allCases.map(\.rawValue))

    init() {
        Task {
            await loadProducts()
            await updateSubscriptionStatus()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Load Products

    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: productIds)
            // Sort by price ascending (weekly < biweekly < monthly < yearly)
            products = storeProducts.sorted { $0.price < $1.price }
        } catch {
            errorMessage = "Failed to load subscription options."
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
                let transaction = try checkVerified(verification)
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

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updateSubscriptionStatus()
        } catch {
            errorMessage = "Restore failed. Please try again."
            print("Restore error: \(error)")
        }
    }

    // MARK: - Transaction Listener

    func listenForTransactions() async {
        for await result in StoreKit.Transaction.updates {
            do {
                let transaction = try checkVerified(result)
                await transaction.finish()
                await updateSubscriptionStatus()
            } catch {
                print("Transaction verification failed: \(error)")
            }
        }
    }

    // MARK: - Subscription Status

    func updateSubscriptionStatus() async {
        var hasActiveSubscription = false

        for await result in StoreKit.Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)

                if transaction.productType == .autoRenewable,
                   transaction.revocationDate == nil {
                    hasActiveSubscription = true
                }
            } catch {
                print("Entitlement verification failed: \(error)")
            }
        }

        isPremium = hasActiveSubscription
    }

    // MARK: - Helpers

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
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
}
