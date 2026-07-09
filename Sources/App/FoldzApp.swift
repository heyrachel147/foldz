import SwiftUI

@main
struct FoldzApp: App {
    @Environment(\.scenePhase) private var scenePhase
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
                .onChange(of: scenePhase) { _, newPhase in
                    guard newPhase == .active else { return }
                    Task {
                        await storeManager.updateSubscriptionStatus()
                    }
                }
        }
    }
}
