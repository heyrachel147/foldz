import SwiftUI

/// Floating demo overlay shown on the first envelope the first time the user
/// reaches the envelope grid. Guides them to tap the envelope to log their
/// first spend — the "aha" moment of the funnel.
struct FirstSpendDemoOverlay: View {
    let envelopeName: String
    let onDismiss: () -> Void

    @State private var chevronOffset: CGFloat = 0
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.green)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Tap \(envelopeName) to log a spend")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("Try it with a small amount — say, $5")
                        .font(.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }

                Spacer()

                Image(systemName: "chevron.left.2")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.green.opacity(0.7))
                    .offset(x: chevronOffset)
            }

            HStack {
                Spacer()
                Button("Got it") {
                    onDismiss()
                }
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.green.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.green.opacity(0.35), lineWidth: 1.5)
        )
        .padding(.horizontal, 12)
        .padding(.top, 6)
        .onAppear {
            withAnimation(
                .easeInOut(duration: 0.8)
                .repeatForever(autoreverses: true)
            ) {
                chevronOffset = -6
            }
        }
    }
}

#Preview {
    FirstSpendDemoOverlay(envelopeName: "Groceries", onDismiss: {})
        .padding()
}
