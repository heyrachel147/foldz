import SwiftUI

/// Screen 1 of the v2 onboarding flow.
/// Aha in 8 seconds: type your real take-home income, see a privacy note right under the field.
struct IncomeInputView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.colorScheme) private var colorScheme
    let onContinue: (Decimal) -> Void

    @State private var incomeText: String = ""
    @FocusState private var isFieldFocused: Bool

    private var parsedIncome: Decimal {
        // Strip everything except digits and a single decimal point.
        let cleaned = incomeText
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: " ", with: "")
        return Decimal(string: cleaned) ?? 0
    }

    private var canContinue: Bool {
        parsedIncome > 0 && parsedIncome <= 999_999
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Mascot + Headline
            VStack(spacing: 16) {
                BrandMascot(.medium)
                    .frame(width: 80, height: 80)

                VStack(spacing: 8) {
                    Text("Money in. Spending out.")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                        .multilineTextAlignment(.center)

                    Text("Stop being surprised.")
                        .font(.subheadline)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)

            // Income field
            VStack(alignment: .leading, spacing: 8) {
                Text("What's your take-home income each month?")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(currencySymbol)
                        .font(.system(size: 32, weight: .light, design: .rounded))
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                    TextField("0", text: $incomeText)
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                        .keyboardType(.decimalPad)
                        .focused($isFieldFocused)
                        .multilineTextAlignment(.leading)
                        .onChange(of: incomeText) { _, newValue in
                            // Soft-cap length to 7 digits before decimal.
                            if newValue.count > 10 {
                                incomeText = String(newValue.prefix(10))
                            }
                        }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(BrandColors.background(for: colorScheme))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(isFieldFocused ? BrandColors.sage.opacity(0.5) : Color.clear, lineWidth: 1.5)
                )

                Text("per month")
                    .font(.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }
            .padding(.horizontal, 24)

            // Privacy note — text matches PrivacyPolicy.md exactly.
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(BrandColors.sage)
                    .padding(.top, 2)

                Text("Your budget data stays on your device. Nothing synced, nothing uploaded.")
                    .font(.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(BrandColors.sageAccent.opacity(0.10))
            )
            .padding(.horizontal, 24)
            .padding(.top, 16)

            Spacer()
            Spacer()

            // Continue button
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                onContinue(parsedIncome)
            } label: {
                Text("Continue")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(canContinue ? BrandColors.sage : BrandColors.dividerStrong)
                    .foregroundColor(BrandColors.cream)
                    .cornerRadius(14)
            }
            .disabled(!canContinue)
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .background(BrandColors.background(for: colorScheme))
        .onAppear {
            // Auto-focus the field so the keyboard appears immediately.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isFieldFocused = true
            }
        }
    }

    private var currencySymbol: String {
        Locale.autoupdatingCurrent.currencySymbol ?? "$"
    }
}

#Preview {
    IncomeInputView(onContinue: { _ in })
        .environmentObject(BudgetStore())
}
