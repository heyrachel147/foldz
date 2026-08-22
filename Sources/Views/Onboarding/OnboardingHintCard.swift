import SwiftUI

struct OnboardingHintCard: View {
    let icon: String
    let text: String
    let tintColor: Color
    var animated: Bool = false
    let onDismiss: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var chevronOffset: CGFloat = 0

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(tintColor)

            Text(text)
                .font(.subheadline)
                .foregroundColor(BrandColors.primaryText(for: colorScheme))

            Spacer()

            if animated {
                Image(systemName: "chevron.left.2")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(tintColor.opacity(0.6))
                    .offset(x: chevronOffset)
                    .onAppear {
                        withAnimation(
                            .easeInOut(duration: 0.8)
                            .repeatForever(autoreverses: true)
                        ) {
                            chevronOffset = -6
                        }
                    }
            }

            Button {
                onDismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(BrandColors.sageMuted)
                    .padding(6)
                    .background(Circle().fill(BrandColors.divider))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(tintColor.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(tintColor.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview {
    VStack(spacing: 16) {
        OnboardingHintCard(
            icon: "hand.tap.fill",
            text: "Tap any envelope to log a spend",
            tintColor: .blue,
            onDismiss: {}
        )

        OnboardingHintCard(
            icon: "hand.draw.fill",
            text: "Swipe left on an envelope for more options",
            tintColor: .orange,
            animated: true,
            onDismiss: {}
        )
    }
    .padding()
}
