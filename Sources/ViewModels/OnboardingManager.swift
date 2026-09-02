import SwiftUI

@MainActor
class OnboardingManager: ObservableObject {
    @AppStorage("foldz_onboarding_welcome_seen") var welcomeSeen: Bool = false
    @AppStorage("foldz_hint_tap_dismissed") var tapHintDismissed: Bool = false
    @AppStorage("foldz_hint_swipe_dismissed") var swipeHintDismissed: Bool = false
    @AppStorage("foldz_hint_spend_sheet_dismissed") var spendSheetHintDismissed: Bool = false
    @AppStorage("foldz_hint_edit_transaction_dismissed") var editTransactionHintDismissed: Bool = false
    @AppStorage("foldz_hint_view_income_dismissed") var viewIncomeHintDismissed: Bool = false
    // v2 funnel: flag the first-spend demo completion. Shown as a floating
    // overlay on the first envelope until the user logs their first transaction.
    @AppStorage("foldz_first_spend_demo_completed") var didCompleteFirstSpendDemo: Bool = false

    // Debug launch-arg signals: set by WelcomeSheet onAppear, read by ContentView body
    @AppStorage("foldz_debug_show_paywall") var debugShowPaywall: Bool = false
    @AppStorage("foldz_debug_show_spend_sheet") var debugShowSpendSheet: Bool = false

    var shouldShowWelcome: Bool { !welcomeSeen }

    /// True when the demo overlay should be shown — i.e. the user has
    /// completed onboarding AND has at least one envelope AND hasn't logged
    /// any transactions yet.
    func shouldShowFirstSpendDemo(hasEnvelopes: Bool, hasTransactions: Bool) -> Bool {
        welcomeSeen && hasEnvelopes && !hasTransactions && !didCompleteFirstSpendDemo
    }

    /// Active list hint, suppressed while the first-spend demo is showing
    /// so only one coaching message appears at a time.
    func activeListHint(hasEnvelopes: Bool, hasTransactions: Bool) -> ListHint? {
        // Suppress all hints while first-spend demo is active
        if shouldShowFirstSpendDemo(hasEnvelopes: hasEnvelopes, hasTransactions: hasTransactions) {
            return nil
        }
        if !tapHintDismissed { return .tapToSpend }
        if !swipeHintDismissed { return .swipeForMore }
        return nil
    }

    var activeListHint: ListHint?

    var shouldShowSpendSheetHint: Bool { !spendSheetHintDismissed }
    var shouldShowEditTransactionHint: Bool { !editTransactionHintDismissed }
    var shouldShowViewIncomeHint: Bool { !viewIncomeHintDismissed }

    enum ListHint {
        case tapToSpend
        case swipeForMore
    }

    func dismissWelcome() {
        welcomeSeen = true
    }

    func dismissTapHint() {
        withAnimation(.easeOut(duration: 0.3)) {
            tapHintDismissed = true
        }
    }

    func dismissSwipeHint() {
        withAnimation(.easeOut(duration: 0.3)) {
            swipeHintDismissed = true
        }
    }

    func dismissSpendSheetHint() {
        withAnimation(.easeOut(duration: 0.3)) {
            spendSheetHintDismissed = true
        }
    }

    func dismissEditTransactionHint() {
        withAnimation(.easeOut(duration: 0.3)) {
            editTransactionHintDismissed = true
        }
    }

    func dismissViewIncomeHint() {
        withAnimation(.easeOut(duration: 0.3)) {
            viewIncomeHintDismissed = true
        }
    }

    /// Reset all onboarding state (for testing)
    func reset() {
        welcomeSeen = false
        tapHintDismissed = false
        swipeHintDismissed = false
        spendSheetHintDismissed = false
        editTransactionHintDismissed = false
        viewIncomeHintDismissed = false
        didCompleteFirstSpendDemo = false
    }

    /// Mark the first-spend demo as complete. Called from SpendSheet after
    /// the first transaction lands.
    func markFirstSpendDemoCompleted() {
        withAnimation(.easeOut(duration: 0.3)) {
            didCompleteFirstSpendDemo = true
        }
    }
}
