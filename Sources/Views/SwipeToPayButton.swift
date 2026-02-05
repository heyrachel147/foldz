import SwiftUI

/// A swipe-to-confirm button that mimics pulling cash out of an envelope
/// Provides haptic feedback and visual animation for a tactile payment experience
struct SwipeToPayButton: View {
    let amount: Decimal
    let onComplete: () -> Void

    @State private var offset: CGFloat = 0
    @State private var isDragging = false
    @GestureState private var dragOffset: CGFloat = 0

    private let trackWidth: CGFloat = 280
    private let handleSize: CGFloat = 56
    private let threshold: CGFloat = 0.85

    var body: some View {
        ZStack(alignment: .leading) {
            // Track background
            RoundedRectangle(cornerRadius: 32)
                .fill(Color.green.opacity(0.15))
                .frame(width: trackWidth, height: 64)

            // Progress fill (grows as user drags)
            RoundedRectangle(cornerRadius: 32)
                .fill(LinearGradient(
                    colors: [.green, .green.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                ))
                .frame(width: currentOffset + handleSize/2, height: 64)

            // Draggable handle
            Circle()
                .fill(Color.green)
                .frame(width: handleSize, height: handleSize)
                .overlay(
                    Image(systemName: "dollarsign")
                        .foregroundColor(.white)
                        .font(.system(size: 24, weight: .bold))
                )
                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                .padding(.leading, 4)
                .offset(x: currentOffset)
                .gesture(
                    DragGesture()
                        .updating($dragOffset) { value, state, _ in
                            state = value.translation.width

                            // Light haptic when dragging starts
                            if !isDragging {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            }
                        }
                        .onChanged { _ in
                            isDragging = true

                            // Medium haptic when crossing threshold
                            let progress = currentOffset / maxOffset
                            if progress > threshold && offset < maxOffset * threshold {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            }
                        }
                        .onEnded { value in
                            let progress = (offset + value.translation.width) / maxOffset
                            if progress > threshold {
                                // Success haptic - payment confirmed
                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    offset = maxOffset
                                }

                                // Complete payment after animation
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    onComplete()
                                }
                            } else {
                                // Snap back - payment cancelled
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    offset = 0
                                }
                            }
                            isDragging = false
                        }
                )

            // Label (fades out as user swipes)
            HStack {
                Spacer()
                Text(amount > 0 ? "Swipe to Pay →" : "Enter amount")
                    .foregroundColor(.green.opacity(0.7))
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
            }
            .opacity(currentOffset < 50 ? 1 : 0)
            .animation(.easeOut(duration: 0.2), value: currentOffset)
        }
        .frame(width: trackWidth, height: 64)
    }

    private var maxOffset: CGFloat {
        trackWidth - handleSize - 8
    }

    private var currentOffset: CGFloat {
        min(max(offset + dragOffset, 0), maxOffset)
    }
}

#Preview {
    VStack(spacing: 30) {
        SwipeToPayButton(amount: 25.50) {
            print("Payment completed!")
        }

        SwipeToPayButton(amount: 0) {
            print("Payment completed!")
        }
    }
    .padding()
}
