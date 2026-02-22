import SwiftUI

@MainActor
class OnboardingManager: ObservableObject {
    @AppStorage("foldz_onboarding_welcome_seen") var welcomeSeen: Bool = false
    @AppStorage("foldz_hint_tap_dismissed") var tapHintDismissed: Bool = false
    @AppStorage("foldz_hint_swipe_dismissed") var swipeHintDismissed: Bool = false
    @AppStorage("foldz_hint_spend_sheet_dismissed") var spendSheetHintDismissed: Bool = false
    @AppStorage("foldz_hint_edit_transaction_dismissed") var editTransactionHintDismissed: Bool = false
    @AppStorage("foldz_hint_view_income_dismissed") var viewIncomeHintDismissed: Bool = false

    var shouldShowWelcome: Bool { !welcomeSeen }

    var activeListHint: ListHint? {
        if !tapHintDismissed { return .tapToSpend }
        if !swipeHintDismissed { return .swipeForMore }
        return nil
    }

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
    }
}
