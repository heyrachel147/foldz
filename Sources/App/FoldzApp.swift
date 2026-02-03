import SwiftUI

@main
struct FoldzApp: App {
    @StateObject private var budgetStore = BudgetStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(budgetStore)
        }
    }
}
