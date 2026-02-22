import SwiftUI

@main
struct FoldzApp: App {
    @StateObject private var budgetStore = BudgetStore()
    @StateObject private var onboardingManager = OnboardingManager()
    @StateObject private var storeManager = StoreManager()
    @StateObject private var reviewManager = ReviewRequestManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(budgetStore)
                .environmentObject(onboardingManager)
                .environmentObject(storeManager)
                .environmentObject(reviewManager)
                .task {
                    await storeManager.listenForTransactions()
                }
                .onChange(of: storeManager.isPremium) { _, newValue in
                    budgetStore.isPremium = newValue
                }
                .onAppear {
                    reviewManager.trackSession()
                }
        }
    }
}
