import SwiftUI

/// Screen 1 of the v2 onboarding flow (step 1 — period is chosen first).
/// Aha: type how much you're budgeting this period, see a privacy note right under the field.
struct IncomeInputView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.colorScheme) private var colorScheme
    var selectedPeriod: BudgetPeriod = .monthly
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
            VStack(spacing: 20) {
                FoldzMascotAnimation(asset: .peek, width: 300)

                VStack(spacing: 12) {
                    Text("Know what's left before you spend.")
                        .font(Typography.welcomeHeadline)
                        .foregroundColor(BrandColors.sageDeep)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)

                    Text("See what's available in each envelope so you can spend with purpose.")
                        .font(Typography.subtitle)
                        .foregroundColor(BrandColors.sageMid)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(.horizontal, 32)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)

            VStack(alignment: .leading, spacing: 8) {
                Text("What should we call you?")
                    .font(Typography.link)
                    .foregroundColor(BrandColors.sageMid)

                TextField("Your name", text: $userName)
                    .font(Typography.bodyMedium)
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .foregroundColor(BrandColors.sageDeep)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(BrandColors.card(for: .light))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .strokeBorder(BrandColors.divider, lineWidth: 1)
                            )
                    )
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 18)

            // Income field
            VStack(alignment: .leading, spacing: 8) {
                Text("How much are you budgeting?")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(currencySymbol)
                        .font(.system(size: 32, weight: .light, design: .rounded))
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                    TextField("0", text: $incomeText)
                        .font(Typography.heroNumber)
                        .foregroundColor(BrandColors.sageDeep)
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
                        .fill(BrandColors.card(for: .light))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(isFieldFocused ? BrandColors.sage.opacity(0.5) : BrandColors.divider, lineWidth: 1.5)
                )

                Text("per \(selectedPeriod.displayName.lowercased())")
                    .font(.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    .accessibilityAddTraits(.isStaticText)
            }
            .padding(.horizontal, 24)

            Spacer()
            Spacer()

            // Continue button
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                onContinue(parsedIncome)
            } label: {
                Text("Continue")
                    .font(.system(size: 17, weight: .medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(canContinue ? BrandColors.sage : BrandColors.dividerStrong)
                    .foregroundColor(BrandColors.cream)
                    .cornerRadius(16)
            }
            .disabled(!canContinue)
            .padding(.horizontal, 24)
            .padding(.bottom, 34)
        }
        .background(BrandColors.cream)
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

    @AppStorage(AppSettings.userNameKey) private var userName: String = ""
}

#Preview {
    IncomeInputView(onContinue: { _ in })
        .environmentObject(BudgetStore())
}
