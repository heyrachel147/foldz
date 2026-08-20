import SwiftUI

/// Screen 2 of the v2 onboarding flow.
/// Let the user split their just-typed income into 3 default envelopes.
/// The "Remaining" counter forces a fully-funded budget on first run.
struct EnvelopeSetupView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    let totalIncome: Decimal
    let onContinue: () -> Void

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
        totalIncome - totalAssigned
    }

    private var isFullyFunded: Bool {
        remaining == 0 && totalAssigned > 0
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header: mascot + text
            HStack(spacing: 12) {
                BrandMascot(.small)
                    .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Split your income")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    Text("You said \(CurrencyFormat.format(totalIncome)) / month")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 12)
            .onAppear {
                if !didInitDefaults {
                    envelopeInputs = Self.makeDefaults(for: totalIncome)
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
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 3]))
                                .foregroundColor(Color(.systemGray4))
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
                        .foregroundColor(.secondary)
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
                onContinue()
            } label: {
                HStack(spacing: 6) {
                    Text("Start budgeting")
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 18, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(isFullyFunded ? BrandColors.sage : BrandColors.dividerStrong)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .disabled(!isFullyFunded)
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    private var remainingColor: Color {
        if remaining == 0 { return .green }
        if remaining < 0 { return .orange }
        return .secondary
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
            amount: totalIncome,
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
                    .foregroundColor(.secondary)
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
                    .fill(Color(.tertiarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isFocused ? Color.green.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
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
