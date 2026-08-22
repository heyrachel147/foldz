import SwiftUI

/// v2 onboarding orchestrator. 4 sequential screens:
/// 1. IncomeInputView — type real take-home
/// 2. EnvelopeSetupView — split into envelopes
/// 3. Period picker — Monthly free, Weekly/Bi-weekly Premium
/// 4. Currency confirm — device locale default + override
///
/// All driven by a single `step` state machine inside this view, presented
/// as a non-dismissible sheet by `ContentView` while `welcomeSeen` is false.
struct WelcomeSheet: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.colorScheme) private var colorScheme
    let onDismiss: () -> Void

    @State private var step: Int = 0
    @State private var capturedIncome: Decimal = 0
    @State private var selectedPeriod: BudgetPeriod = .monthly
    @State private var selectedCurrencyCode: String = Locale.autoupdatingCurrent.currency?.identifier ?? "USD"
    @State private var showPaywall = false
    #if DEBUG
    @State private var didApplyLaunchArg = false
    #endif

    var body: some View {
        VStack(spacing: 0) {
            switch step {
            case 0:
                IncomeInputView { income in
                    capturedIncome = income
                    withAnimation(.easeInOut(duration: 0.3)) {
                        step = 1
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .leading)
                ))
            case 1:
                EnvelopeSetupView(totalIncome: capturedIncome) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        step = 2
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .leading)
                ))
            case 2:
                periodStep
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .move(edge: .leading)
                    ))
            default:
                currencyStep
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .move(edge: .leading)
                    ))
            }
        }
        .background(BrandColors.background(for: colorScheme))
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .interactiveDismissDisabled()
        .animation(.easeInOut(duration: 0.3), value: step)
        .sheet(isPresented: $showPaywall) {
            PaywallView(context: .period)
                .environmentObject(storeManager)
        }
        .onAppear {
            #if DEBUG
            let args = ProcessInfo.processInfo.arguments
            if args.contains("-resetWelcomeState") {
                didApplyLaunchArg = false
                step = 0
                // Reset UserDefaults so WelcomeSheet appears on next launch
                UserDefaults.standard.set(false, forKey: "foldz_onboarding_welcome_seen")
            }
            if !didApplyLaunchArg {
                didApplyLaunchArg = true
                if args.contains("-showPaywall") {
                    // Signal ContentView via UserDefaults BEFORE dismissing
                    // ContentView reads onboardingManager.debugShowPaywall (backed by @AppStorage)
                    UserDefaults.standard.set(true, forKey: "foldz_debug_show_paywall")
                    onDismiss()
                    return
                }
                if args.contains("-showSpendSheet") {
                    // Signal ContentView via UserDefaults BEFORE dismissing
                    UserDefaults.standard.set(true, forKey: "foldz_debug_show_spend_sheet")
                    onDismiss()
                    return
                }
                if args.contains("-skipWelcome") { onDismiss(); return }
                if args.contains("-welcomeStep0") { step = 0; return }
                if args.contains("-welcomeStep1") { capturedIncome = 3200; step = 1; return }
                if args.contains("-welcomeStep2") { capturedIncome = 3200; step = 2; return }
                if args.contains("-welcomeStep3") { capturedIncome = 3200; step = 3; return }
            }
            #endif
        }
    }

    // MARK: - Step 3: Period Selection

    private var periodStep: some View {
        VStack(spacing: 0) {
            Spacer()

            // Mascot
            ZStack {
                Circle()
                    .fill(BrandColors.sageAccent.opacity(0.18))
                    .frame(width: 80, height: 80)
                BrandMascot(.medium, animateBlink: true)
                    .frame(width: 70, height: 70)
                    .accessibilityLabel("Foldz mascot")
            }
            .padding(.bottom, 20)

            Text("Choose your budget period")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(BrandColors.primaryText(for: colorScheme))
                .padding(.bottom, 8)

            Text("How often do you want to reset your spending?")
                .font(.subheadline)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.bottom, 28)

            VStack(spacing: 12) {
                ForEach(BudgetPeriod.allCases, id: \.self) { period in
                    let isLocked = !storeManager.isPremium && period != .monthly
                    PeriodOptionCard(
                        period: period,
                        isSelected: selectedPeriod == period,
                        isPremiumLocked: isLocked,
                        onTap: {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if isLocked {
                                showPaywall = true
                            } else {
                                selectedPeriod = period
                            }
                        },
                        colorScheme: colorScheme
                    )
                }
            }
            .padding(.horizontal, 24)

            Spacer()
            Spacer()

            VStack(spacing: 10) {
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    budgetStore.setBudgetPeriod(selectedPeriod)
                    withAnimation(.easeInOut(duration: 0.3)) {
                        step = 3
                    }
                } label: {
                    Text("Next")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(BrandColors.sage)
                        .foregroundColor(BrandColors.cream)
                        .cornerRadius(14)
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        step = 1
                    }
                } label: {
                    Text("Back")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    // MARK: - Step 4: Currency confirmation

    private static let supportedCurrencies: [(code: String, name: String, symbol: String)] = [
        ("USD", "US Dollar", "$"),
        ("SGD", "Singapore Dollar", "S$"),
        ("AUD", "Australian Dollar", "A$"),
        ("EUR", "Euro", "€"),
        ("GBP", "British Pound", "£"),
        ("CAD", "Canadian Dollar", "C$"),
        ("JPY", "Japanese Yen", "¥"),
        ("INR", "Indian Rupee", "₹"),
    ]

    private var currencyStep: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle()
                    .fill(BrandColors.sageAccent.opacity(0.18))
                    .frame(width: 80, height: 80)
                BrandMascot(.medium, animateBlink: true)
                    .frame(width: 70, height: 70)
                    .accessibilityLabel("Foldz mascot")
            }
            .padding(.bottom, 20)

            Text("Your money, your currency")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(BrandColors.primaryText(for: colorScheme))
                .padding(.bottom, 8)
                .multilineTextAlignment(.center)

            Text("We'll use this for all your envelope amounts.")
                .font(.subheadline)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.bottom, 24)

            ScrollView {
                VStack(spacing: 8) {
                    ForEach(Self.supportedCurrencies, id: \.code) { currency in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            selectedCurrencyCode = currency.code
                        } label: {
                            HStack {
                                Text(currency.symbol)
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                    .frame(width: 36, alignment: .leading)
                                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                                Text(currency.name)
                                    .font(.subheadline)
                                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                                Spacer()

                                Text(currency.code)
                                    .font(.caption)
                                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                                if selectedCurrencyCode == currency.code {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(BrandColors.sage)
                                        .font(.system(size: 18))
                                } else {
                                    Circle()
                                        .strokeBorder(BrandColors.dividerStrong, lineWidth: 1.5)
                                        .frame(width: 18, height: 18)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(selectedCurrencyCode == currency.code
                                          ? BrandColors.sage.opacity(0.08)
                                          : BrandColors.background(for: colorScheme))
                            )
                        }
                    }
                }
                .padding(.horizontal, 24)
            }

            Spacer()

            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                UserDefaults.standard.set(selectedCurrencyCode, forKey: "foldz_currency_code")
                onDismiss()
            } label: {
                Text("Start budgeting")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(BrandColors.sage)
                    .foregroundColor(BrandColors.cream)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Period Option Card (kept from v1, used here)

private struct PeriodOptionCard: View {
    let period: BudgetPeriod
    let isSelected: Bool
    var isPremiumLocked: Bool = false
    let onTap: () -> Void
    let colorScheme: ColorScheme

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Image(systemName: period.iconName)
                    .font(.system(size: 20))
                    .foregroundColor(isPremiumLocked ? BrandColors.mutedText(for: colorScheme) : (isSelected ? BrandColors.sage : BrandColors.secondaryText(for: colorScheme)))
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(period.displayName)
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(isPremiumLocked ? BrandColors.mutedText(for: colorScheme) : BrandColors.primaryText(for: colorScheme))

                        if isPremiumLocked {
                            Text("Premium")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(BrandColors.cream)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(BrandColors.overBudget))
                        }
                    }

                    Text(period.description)
                        .font(.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }

                Spacer()

                if isPremiumLocked {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundColor(BrandColors.mutedText(for: colorScheme))
                } else if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(BrandColors.sage)
                } else {
                    Circle()
                        .strokeBorder(BrandColors.dividerStrong, lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isPremiumLocked ? BrandColors.background(for: colorScheme) : (isSelected ? BrandColors.sage.opacity(0.08) : BrandColors.background(for: colorScheme)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected && !isPremiumLocked ? BrandColors.sage.opacity(0.3) : Color.clear, lineWidth: 1.5)
            )
        }
    }
}

#Preview {
    Text("Background")
        .sheet(isPresented: .constant(true)) {
            WelcomeSheet(onDismiss: {})
                .environmentObject(BudgetStore())
                .environmentObject(StoreManager())
        }
}
