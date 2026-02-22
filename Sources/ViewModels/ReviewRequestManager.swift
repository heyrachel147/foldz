import StoreKit
import SwiftUI

@MainActor
final class ReviewRequestManager: ObservableObject {
    @AppStorage("review_last_prompt") private var lastPrompt: TimeInterval = 0
    @AppStorage("review_session_count") private var sessionCount: Int = 0
    @AppStorage("review_first_launch") private var firstLaunch: TimeInterval = Date().timeIntervalSince1970

    func trackSession() {
        sessionCount += 1
    }

    func requestIfAppropriate() {
        let now = Date().timeIntervalSince1970
        let daysSinceFirst = (now - firstLaunch) / 86400
        let daysSinceLast = (now - lastPrompt) / 86400

        guard sessionCount >= 3 else { return }
        guard daysSinceFirst >= 7 else { return }
        guard daysSinceLast >= 90 else { return }

        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: scene)
            lastPrompt = now
        }
    }
}
