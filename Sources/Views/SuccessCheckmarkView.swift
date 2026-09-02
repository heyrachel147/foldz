import SwiftUI

/// Animated checkmark that appears on successful payment
struct SuccessCheckmarkView: View {
    @State private var checkmarkScale: CGFloat = 0
    @State private var checkmarkRotation: Double = -45
    @State private var circleScale: CGFloat = 0

    var body: some View {
        ZStack {
            // Success circle background
            Circle()
                .stroke(Color.green, lineWidth: 3)
                .frame(width: 60, height: 60)
                .scaleEffect(circleScale)

            Circle()
                .fill(Color.green.opacity(0.1))
                .frame(width: 60, height: 60)
                .scaleEffect(circleScale)

            // Checkmark
            Image(systemName: "checkmark")
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.green)
                .scaleEffect(checkmarkScale)
                .rotationEffect(.degrees(checkmarkRotation))
        }
        .onAppear {
            // Circle appears first
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                circleScale = 1.0
            }

            // Checkmark pops in with rotation
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.2)) {
                checkmarkScale = 1.0
                checkmarkRotation = 0
            }

            // Haptic feedback
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }
}

/// Full success overlay shown after recording a spend.
/// The primary message is the remaining balance — the actual output of the action.
struct SpendSuccessOverlay: View {
    let envelopeName: String
    let newRemaining: Decimal
    @Binding var isShowing: Bool

    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8

    var body: some View {
        if isShowing {
            ZStack {
                // Semi-transparent background
                Color.black.opacity(0.3)
                    .ignoresSafeArea()

                VStack(spacing: 12) {
                    // Remaining balance — the hero message
                    Text("\(CurrencyFormat.format(newRemaining)) left in \(envelopeName)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(remainingColor)
                        .multilineTextAlignment(.center)
                        .contentTransition(.numericText())

                    Text("Spend recorded")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(32)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                )
                .scaleEffect(scale)
                .opacity(opacity)
            }
            .onAppear {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    opacity = 1.0
                    scale = 1.0
                }

                // Auto-dismiss after delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        opacity = 0
                        scale = 0.8
                    }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        isShowing = false
                    }
                }
            }
        }
    }

    private var remainingColor: Color {
        if newRemaining <= 0 { return .red }
        if newRemaining < 20 { return .orange }
        return .green
    }
}

/// Full success overlay that can be shown over content
struct SuccessOverlay: View {
    let message: String
    @Binding var isShowing: Bool

    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8

    var body: some View {
        if isShowing {
            ZStack {
                // Semi-transparent background
                Color.black.opacity(0.3)
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    SuccessCheckmarkView()

                    Text(message)
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                .padding(32)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                )
                .scaleEffect(scale)
                .opacity(opacity)
            }
            .onAppear {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    opacity = 1.0
                    scale = 1.0
                }

                // Auto-dismiss after delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        opacity = 0
                        scale = 0.8
                    }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        isShowing = false
                    }
                }
            }
        }
    }
}

#Preview("Checkmark") {
    SuccessCheckmarkView()
}

#Preview("Overlay") {
    SuccessOverlay(message: "Payment Confirmed!", isShowing: .constant(true))
}

#Preview("Spend success") {
    SpendSuccessOverlay(
        envelopeName: "Groceries",
        newRemaining: 168,
        isShowing: .constant(true)
    )
}
