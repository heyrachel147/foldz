import SwiftUI

/// Screen 2 of the v2 onboarding flow.
/// Let the user split their just-typed income into 3 default envelopes.
/// The "Remaining" counter forces a fully-funded budget on first run.
struct EnvelopeSetupView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.colorScheme) private var colorScheme
    var totalIncome: Decimal?
    var onContinue: (() -> Void)?

    #if DEBUG
    @AppStorage("foldz_preview_mode") private var previewMode: Bool = false
    #endif

    @State private var envelopeInputs: [DraftEnvelope] = []
    @State private var didInitDefaults = false
    @FocusState private var focusedField: Int?

    struct DraftEnvelope: Identifiable {
        let id = UUID()
        var name: String
        var iconName: String
        var colorHex: String
        var amountText: String
    }

    private static func makeDefaults(for income: Decimal) -> [DraftEnvelope] {
        // Suggest 25/35/10 split (Groceries/Rent/Transport). J's default.
        let incomeNum = NSDecimalNumber(decimal: income)
        let gNum = incomeNum.multiplying(by: 25).dividing(by: 100)
        let rNum = incomeNum.multiplying(by: 35).dividing(by: 100)
        let tNum = incomeNum.multiplying(by: 10).dividing(by: 100)
        let g = gNum.rounding(accordingToBehavior:
            NSDecimalNumberHandler(roundingMode: .plain, scale: 0, raiseOnExactness: false, raiseOnOverflow: false, raiseOnUnderflow: false, raiseOnDivideByZero: false)
        ).decimalValue
        let r = rNum.rounding(accordingToBehavior:
            NSDecimalNumberHandler(roundingMode: .plain, scale: 0, raiseOnExactness: false, raiseOnOverflow: false, raiseOnUnderflow: false, raiseOnDivideByZero: false)
        ).decimalValue
        let t = tNum.rounding(accordingToBehavior:
            NSDecimalNumberHandler(roundingMode: .plain, scale: 0, raiseOnExactness: false, raiseOnOverflow: false, raiseOnUnderflow: false, raiseOnDivideByZero: false)
        ).decimalValue
        return [
            DraftEnvelope(name: "Groceries", iconName: "cart.fill", colorHex: "#88B04B",
                          amountText: g > 0 ? "\(Int(truncating: g as NSNumber))" : ""),
            DraftEnvelope(name: "Rent / Mortgage", iconName: "house.fill", colorHex: "#4A8C6F",
                          amountText: r > 0 ? "\(Int(truncating: r as NSNumber))" : ""),
            DraftEnvelope(name: "Transport", iconName: "car.fill", colorHex: "#5C8A99",
                          amountText: t > 0 ? "\(Int(truncating: t as NSNumber))" : ""),
        ]
    }

    private var totalAssigned: Decimal {
        envelopeInputs.reduce(Decimal.zero) { $0 + parsed($1.amountText) }
    }

    private var remaining: Decimal {
        effectiveIncome - totalAssigned
    }

    /// Effective income with a debug default so the view always renders in screenshot mode.
    private var effectiveIncome: Decimal {
        #if DEBUG
        if totalIncome == nil || previewMode {
            return 100_000
        }
        #endif
        return totalIncome ?? 100_000
    }

    /// Safe continue handler — no-ops in preview/screenshot mode.
    private func safeOnContinue() {
        #if DEBUG
        if previewMode { return }
        #endif
        onContinue?()
    }

    /// User must allocate at least something, but doesn't need to fill 100% to proceed.
    /// The "Remaining" counter is informational guidance, not a hard gate.
    private var isReadyToContinue: Bool {
        totalAssigned > 0
    }

    var body: some View {
        VStack(spacing: 0) {
            // ── Centered mascot + coaching bubble (Step 1 highlight) ──────────
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(BrandColors.sageAccent.opacity(0.18))
                        .frame(width: 80, height: 80)
                    BrandMascot(.medium, animateBlink: true)
                        .frame(width: 70, height: 70)
                        .accessibilityLabel("Foldz mascot")
                }

                // Speech bubble
                HStack(spacing: 6) {
                    Image(systemName: "text.bubble.fill")
                        .font(.system(size: 13))
                        .foregroundColor(BrandColors.sage)
                    Text("Split your income — tap an envelope to edit")
                        .font(.subheadline)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(BrandColors.sage.opacity(0.08))
                )
                .accessibilityLabel("Instructions: Split your income across envelopes. Tap an envelope to edit the amount.")

                // Inline title (below bubble, so the banner is self-contained)
                Text("Split your income")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                Text("You said \(CurrencyFormat.format(effectiveIncome)) / month")
                    .font(.subheadline)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }
            .padding(.top, 16)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(BrandColors.background(for: colorScheme))
            )
            .padding(.horizontal, 16)
            .onAppear {
                if !didInitDefaults {
                    envelopeInputs = Self.makeDefaults(for: effectiveIncome)
                    didInitDefaults = true
                }
            }

            // Envelope rows
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(Array(envelopeInputs.enumerated()), id: \.element.id) { idx, draft in
                        EnvelopeInputRow(
                            draft: draft,
                            isFocused: focusedField == idx,
                            onAmountChange: { newValue in
                                envelopeInputs[idx].amountText = newValue
                            },
                            onFocus: { focusedField = idx }
                        )
                    }

                    // "+ Add envelope" placeholder
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        envelopeInputs.append(DraftEnvelope(
                            name: "New Envelope",
                            iconName: "folder",
                            colorHex: "#9B7EBD",
                            amountText: ""
                        ))
                        focusedField = envelopeInputs.count - 1
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle")
                            Text("Add envelope")
                        }
                        .font(.subheadline)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 3]))
                                .foregroundColor(BrandColors.dividerColor(for: colorScheme))
                        )
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 24)
            }

            // Remaining counter
            VStack(spacing: 4) {
                Divider()
                HStack {
                    Text("Remaining")
                        .font(.subheadline)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    Spacer()
                    Text(CurrencyFormat.format(remaining))
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(remainingColor)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
            }

            // Continue button
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                commitEnvelopes()
                safeOnContinue()
            } label: {
                HStack(spacing: 6) {
                    Text("Start budgeting")
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 18, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(isReadyToContinue ? BrandColors.sage : BrandColors.dividerStrong)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .disabled(!isReadyToContinue)
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    private var remainingColor: Color {
        if remaining == 0 { return BrandColors.sage }
        if remaining < 0 { return .orange }
        return BrandColors.primaryText(for: colorScheme)
    }

    private func parsed(_ text: String) -> Decimal {
        let cleaned = text
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: " ", with: "")
        return Decimal(string: cleaned) ?? 0
    }

    private func commitEnvelopes() {
        // Clear any seeded defaults first (idempotent).
        for envelope in budgetStore.envelopes where envelope.isArchived == false {
            budgetStore.permanentlyDeleteEnvelope(envelope)
        }
        // Create the user's drafted envelopes.
        for draft in envelopeInputs {
            let amount = parsed(draft.amountText)
            guard amount > 0 else { continue }
            budgetStore.createEnvelope(
                name: draft.name,
                budgetedAmount: amount,
                colorHex: draft.colorHex,
                iconName: draft.iconName
            )
        }
        // Persist the income as the first record.
        budgetStore.addIncome(
            amount: effectiveIncome,
            note: "Starting income",
            isRecurring: false
        )
    }
}

private struct EnvelopeInputRow: View {
    let draft: EnvelopeSetupView.DraftEnvelope
    let isFocused: Bool
    let onAmountChange: (String) -> Void
    let onFocus: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var amountFocused: Bool

    private var color: Color {
        Color(hex: draft.colorHex) ?? .green
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.18))
                    .frame(width: 40, height: 40)
                Image(systemName: draft.iconName)
                    .font(.system(size: 17))
                    .foregroundColor(color)
            }

            Text(draft.name)
                .font(.subheadline)
                .fontWeight(.medium)

            Spacer()

            HStack(spacing: 4) {
                Text("$")
                    .font(.subheadline)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                TextField("0", text: Binding(
                    get: { draft.amountText },
                    set: { onAmountChange($0) }
                ))
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
                .focused($amountFocused)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(BrandColors.inputFill(for: colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isFocused ? BrandColors.sage.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(BrandColors.rowFill(for: colorScheme))
        )
        .onChange(of: amountFocused) { _, focused in
            if focused { onFocus() }
        }
    }
}

#Preview {
    EnvelopeSetupView(totalIncome: 3200, onContinue: {})
        .environmentObject(BudgetStore())
}
