import SwiftUI

struct SpendSheet: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var onboardingManager: OnboardingManager
    @EnvironmentObject var storeManager: StoreManager
    @EnvironmentObject var reviewManager: ReviewRequestManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    let envelope: Envelope

    @State private var amount: Decimal = 0
    @State private var showingBreakEnvelope = false
    @State private var showingSuccess = false
    @State private var showingExactAmount = false
    @State private var exactAmountText = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Onboarding hint
                if onboardingManager.shouldShowSpendSheetHint {
                    HStack(spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.yellow)
                        Text("Quick add: tap amounts to add them together.")
                            .font(.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        Spacer()
                        Button {
                            onboardingManager.dismissSpendSheetHint()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                .padding(4)
                                .background(Circle().fill(BrandColors.softFill(for: colorScheme)))
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.yellow.opacity(0.08))
                    )
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                // SECTION 1: Context Header
                VStack(spacing: 8) {
                    Text(envelope.name)
                        .font(.title2)
                        .fontWeight(.bold)

                    HStack {
                        Text("Remaining")
                            .font(.subheadline)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        Text(CurrencyFormat.format(remaining))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(remainingColor)
                    }
                }
                .padding(.top)

                // SECTION 2: Amount Display (large, prominent)
                HStack {
                    Text(currencySymbol)
                        .font(.system(size: 32, weight: .light))
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    Text(amountDisplayText)
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                        .contentTransition(.numericText())
                }
                .frame(height: 80)

                // SECTION 3: Quick Amount Grid (primary input method)
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        QuickAmountButton(value: 1, currentAmount: $amount)
                        QuickAmountButton(value: 2, currentAmount: $amount)
                        QuickAmountButton(value: 5, currentAmount: $amount)
                    }

                    HStack(spacing: 12) {
                        QuickAmountButton(value: 10, currentAmount: $amount)
                        QuickAmountButton(value: 20, currentAmount: $amount)
                        QuickAmountButton(value: 50, currentAmount: $amount)
                    }

                    HStack(spacing: 12) {
                        QuickAmountButton(value: 100, currentAmount: $amount)
                        ClearButton(currentAmount: $amount)
                        // Hidden spacer for symmetry
                        Color.clear
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                    }
                }
                .padding(.horizontal)

                // SECTION 4: Optional Keyboard Entry (secondary, opt-in)
                Button(action: {
                    exactAmountText = amount > 0 ? "\(amount)" : ""
                    showingExactAmount = true
                }) {
                    Text("Enter exact amount")
                        .font(.callout)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }

                Spacer()

                // SECTION 5: Confirm Button (smart color preview)
                VStack(spacing: 12) {
                    Button(action: handleSpend) {
                        HStack {
                            Image(systemName: willBreak ? "exclamationmark.triangle" : "checkmark.circle")
                            Text(willBreak ? "Review spend" : "Spend \(CurrencyFormat.format(amount))")
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(confirmButtonColor)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                    }
                    .disabled(amount == 0)

                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.body)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents(ProcessInfo.processInfo.arguments.contains("-screenshotCleanMode") ? [.large] : [.medium, .large])
        .presentationDragIndicator(.visible)
        .alert("Enter Amount", isPresented: $showingExactAmount) {
            TextField("0.00", text: $exactAmountText)
                .keyboardType(.decimalPad)
            Button("Set") {
                if let parsed = Decimal(string: exactAmountText), parsed > 0 {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        amount = parsed
                    }
                }
                exactAmountText = ""
            }
            Button("Cancel", role: .cancel) {
                exactAmountText = ""
            }
        } message: {
            Text("Enter the exact spend amount")
        }
        .overlay {
            SpendSuccessOverlay(
                envelopeName: envelope.name,
                newRemaining: remaining - amount,
                isShowing: $showingSuccess
            )
        }
        .sheet(isPresented: $showingBreakEnvelope) {
            BreakEnvelopeSheet(
                envelope: envelope,
                spendAmount: amount,
                remaining: remaining,
                onCancel: { showingBreakEnvelope = false },
                onReduceAmount: { reducedAmount in
                    amount = reducedAmount
                    showingBreakEnvelope = false
                    executeSpend()
                },
                onTransfer: { sourceEnvelopeId in
                    executeTransfer(from: sourceEnvelopeId)
                    showingBreakEnvelope = false
                }
            )
            .environmentObject(budgetStore)
        }
    }

    // MARK: - Computed Properties

    private var remaining: Decimal {
        budgetStore.remainingAmount(for: envelope)
    }

    private var willBreak: Bool {
        amount > remaining
    }

    private var confirmButtonColor: Color {
        if amount == 0 { return BrandColors.dotInactive }
        if willBreak { return .orange }

        // Preview post-spend state color
        let postSpendRemaining = remaining - amount
        let usagePercent = 1.0 - (Double(truncating: postSpendRemaining as NSNumber) /
                                   Double(truncating: envelope.budgetedAmount as NSNumber))

        if usagePercent > 0.9 { return .red }      // Will be in red zone
        if usagePercent > 0.6 { return .orange }   // Will be in yellow zone
        return .green                               // Will stay in green zone
    }

    private var remainingColor: Color {
        let usagePercent = 1.0 - (Double(truncating: remaining as NSNumber) /
                                   Double(truncating: envelope.budgetedAmount as NSNumber))
        if usagePercent > 0.9 { return .red }
        if usagePercent > 0.6 { return .orange }
        return .green
    }

    private var currencySymbol: String {
        Locale.autoupdatingCurrent.currencySymbol ?? "$"
    }

    // MARK: - Actions

    private func handleSpend() {
        if willBreak {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            showingBreakEnvelope = true
        } else {
            executeSpend()
        }
    }

    private func executeSpend() {
        budgetStore.addTransaction(amount: amount, envelopeId: envelope.id, note: nil)

        if onboardingManager.shouldShowSpendSheetHint {
            onboardingManager.dismissSpendSheetHint()
        }

        // v2 funnel: first-spend demo completion.
        if !onboardingManager.didCompleteFirstSpendDemo {
            onboardingManager.markFirstSpendDemoCompleted()
        }

        showingSuccess = true
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        reviewManager.requestIfAppropriate()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }

    private var amountDisplayText: String {
        if amount == 0 {
            return "0"
        }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: amount as NSNumber) ?? "\(amount)"
    }

    private func executeTransfer(from sourceEnvelopeId: UUID) {
        let coverAmount = amount - remaining

        // Add transfer transaction (deduct from source)
        budgetStore.addTransaction(
            amount: coverAmount,
            envelopeId: sourceEnvelopeId,
            note: "→ \(envelope.name)"
        )

        // Add spend transaction (deduct from target)
        budgetStore.addTransaction(
            amount: amount,
            envelopeId: envelope.id,
            note: "Covered by transfer"
        )

        reviewManager.requestIfAppropriate()

        showingSuccess = true
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }

}

// MARK: - Quick Amount Button Component

struct QuickAmountButton: View {
    let value: Int
    @Binding var currentAmount: Decimal

    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                currentAmount += Decimal(value)
            }
        }) {
            Text("+\(value)")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(Color.green.opacity(0.15))
                .foregroundColor(.green)
                .cornerRadius(12)
        }
    }
}

// MARK: - Clear Button Component

struct ClearButton: View {
    @Binding var currentAmount: Decimal
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                currentAmount = 0
            }
        }) {
            Image(systemName: "delete.left")
                .font(.system(size: 20, weight: .semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(BrandColors.softFill(for: colorScheme))
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                .cornerRadius(12)
        }
    }
}
