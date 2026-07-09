import SwiftUI

struct WelcomeSheet: View {
    @EnvironmentObject var budgetStore: BudgetStore
    let onDismiss: () -> Void

    @State private var step = 0
    @State private var selectedPeriod: BudgetPeriod = .monthly

    var body: some View {
        VStack(spacing: 0) {
            switch step {
            case 0:
                welcomeStep
            case 1:
                envelopeIntroStep
            default:
                periodStep
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .interactiveDismissDisabled()
        .animation(.easeInOut(duration: 0.3), value: step)
    }

    // MARK: - Step 1: Welcome

    private var welcomeStep: some View {
        VStack(spacing: 0) {
            Spacer()

            // App icon
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 80, height: 80)

                Image(systemName: "folder.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.green)
            }
            .padding(.bottom, 20)

            // Headline
            Text("Welcome to Foldz")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .padding(.bottom, 8)

            Text("Budget with cash envelopes")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.bottom, 32)

            // Feature rows
            VStack(spacing: 20) {
                FeatureRow(
                    icon: "folder.fill",
                    color: .green,
                    title: "Split your budget",
                    description: "Divide your income into envelopes for each spending category"
                )

                FeatureRow(
                    icon: "hand.tap.fill",
                    color: .blue,
                    title: "Tap to spend",
                    description: "Tap any envelope to quickly log what you spent"
                )

                FeatureRow(
                    icon: "hand.draw.fill",
                    color: .orange,
                    title: "Swipe for more",
                    description: "Swipe left on an envelope to view details, edit, or delete"
                )
            }
            .padding(.horizontal, 24)

            Spacer()
            Spacer()

            // Next button
            Button {
                withAnimation {
                    step = 1
                }
            } label: {
                Text("Next")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    // MARK: - Step 2: Envelope Intro

    private var envelopeIntroStep: some View {
        VStack(spacing: 0) {
            Spacer()

            // Icon
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 80, height: 80)

                Image(systemName: "tray.full")
                    .font(.system(size: 36))
                    .foregroundColor(.green)
            }
            .padding(.bottom, 20)

            // Headline
            Text("How envelopes work")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .padding(.bottom, 8)

            Text("Assign money first, then spend from each envelope.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.bottom, 20)

            // Simple preview card
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Groceries")
                            .font(.headline)
                        Text("\(CurrencyFormat.format(120)) left")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.secondarySystemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color.green.opacity(0.18), lineWidth: 1)
                )

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.systemGray5))
                            .frame(height: 10)

                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.green)
                            .frame(width: geo.size.width * 0.65, height: 10)
                    }
                }
                .frame(height: 10)
                .padding(.horizontal, 6)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)

            // 3 rules
            VStack(spacing: 16) {
                FeatureRow(
                    icon: "tray.full",
                    color: .green,
                    title: "Assign first",
                    description: "Put money into envelopes"
                )

                FeatureRow(
                    icon: "minus.circle",
                    color: .blue,
                    title: "Spend from envelopes",
                    description: "Each spend reduces the balance"
                )

                FeatureRow(
                    icon: "arrow.left.arrow.right",
                    color: .orange,
                    title: "Empty = decision",
                    description: "Stop spending or move money from another envelope"
                )
            }
            .padding(.horizontal, 24)

            Spacer()
            Spacer()

            // Actions
            VStack(spacing: 10) {
                Button {
                    withAnimation {
                        step = 2
                    }
                } label: {
                    Text("Next")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(14)
                }

                Button {
                    withAnimation {
                        step = 0
                    }
                } label: {
                    Text("Back")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    // MARK: - Step 3: Period Selection

    private var periodStep: some View {
        VStack(spacing: 0) {
            Spacer()

            // Icon
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.15))
                    .frame(width: 80, height: 80)

                Image(systemName: "calendar")
                    .font(.system(size: 36))
                    .foregroundColor(.blue)
            }
            .padding(.bottom, 20)

            // Headline
            Text("Choose your budget period")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .padding(.bottom, 8)

            Text("How often do you want to reset your spending?")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.bottom, 28)

            // Period cards
            VStack(spacing: 12) {
                ForEach(BudgetPeriod.allCases, id: \.self) { period in
                    let isLocked = period != .monthly
                    PeriodOptionCard(
                        period: period,
                        isSelected: selectedPeriod == period,
                        isPremiumLocked: isLocked
                    ) {
                        if !isLocked {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            selectedPeriod = period
                        }
                    }
                }
            }
            .padding(.horizontal, 24)

            Spacer()
            Spacer()

            // Get Started button
            Button {
                budgetStore.setBudgetPeriod(selectedPeriod)
                onDismiss()
            } label: {
                Text("Get Started")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Period Option Card

private struct PeriodOptionCard: View {
    let period: BudgetPeriod
    let isSelected: Bool
    var isPremiumLocked: Bool = false
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Image(systemName: period.iconName)
                    .font(.system(size: 20))
                    .foregroundColor(isPremiumLocked ? .secondary : (isSelected ? .green : .secondary))
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(period.displayName)
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(isPremiumLocked ? .secondary : .primary)

                        if isPremiumLocked {
                            Text("Premium")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.orange))
                        }
                    }

                    Text(period.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if isPremiumLocked {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.green)
                } else {
                    Circle()
                        .strokeBorder(Color(.systemGray4), lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isPremiumLocked ? Color(.secondarySystemBackground) : (isSelected ? Color.green.opacity(0.08) : Color(.secondarySystemBackground)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected && !isPremiumLocked ? Color.green.opacity(0.3) : Color.clear, lineWidth: 1.5)
            )
        }
        .disabled(isPremiumLocked)
    }
}

// MARK: - Feature Row

private struct FeatureRow: View {
    let icon: String
    let color: Color
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.12))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(nil)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .layoutPriority(1)

            Spacer()
        }
    }
}

#Preview {
    Text("Background")
        .sheet(isPresented: .constant(true)) {
            WelcomeSheet(onDismiss: {})
                .environmentObject(BudgetStore())
        }
}
