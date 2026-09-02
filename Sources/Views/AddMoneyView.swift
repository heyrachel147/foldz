//
//  AddMoneyView.swift
//  Foldz
//
//  Add money to a specific envelope. Shows large amount display,
//  numeric keypad, and green "Add money" CTA with new-balance preview.
//  Matches contact-sheet spec ("Add money to Groceries", $50 → $170).
//

import SwiftUI

struct AddMoneyView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    let envelope: Envelope
    @State private var amountText: String = ""
    @State private var showingSuccess = false

    private var amount: Decimal {
        Decimal(string: amountText) ?? 0
    }

    private var newBalance: Decimal {
        budgetStore.remainingAmount(for: envelope) + amount
    }

    private var currencySymbol: String {
        Locale.autoupdatingCurrent.currencySymbol ?? "$"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("Add money to \(envelope.name)")
                        .font(Typography.formHeader)
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))

                    if amount > 0 {
                        Text("New balance will be \(CurrencyFormat.format(newBalance))")
                            .font(Typography.subtitle)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    }
                }
                .padding(.top, 16)

                Spacer()

                // Amount display
                VStack(spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(currencySymbol)
                            .font(Typography.title)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                        Text(amountText.isEmpty ? "0" : amountText)
                            .font(Typography.heroNumber)
                            .foregroundColor(amount > 0 ? BrandColors.safe : BrandColors.primaryText(for: colorScheme))
                            .contentTransition(.numericText())
                    }
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: amount)

                    if amount > 0 {
                        Text("+\(CurrencyFormat.format(amount))")
                            .font(Typography.caption)
                            .foregroundColor(BrandColors.safe)
                    }
                }

                // Keypad
                NumericKeypadView(amountText: $amountText)
                    .padding(.horizontal, 24)

                Spacer()

                // CTA
                VStack(spacing: 12) {
                    Button {
                        executeAdd()
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text(amountText.isEmpty ? "Add money" : "Add \(currencySymbol)\(amountText)")
                        }
                        .font(Typography.cta)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(amount > 0 ? BrandColors.sage : BrandColors.dotInactive)
                        .foregroundColor(BrandColors.cream)
                        .cornerRadius(14)
                    }
                    .disabled(amount <= 0)

                    Button("Cancel") {
                        dismiss()
                    }
                    .font(Typography.toolbarButton)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .background(BrandColors.background(for: colorScheme))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(Typography.toolbarButton)
                    .foregroundColor(BrandColors.sage)
                }
            }
            .overlay {
                if showingSuccess {
                    AddMoneySuccessOverlay(amount: amount, newBalance: newBalance, onDismiss: {
                        showingSuccess = false
                        dismiss()
                    })
                }
            }
        }
    }

    private func executeAdd() {
        guard amount > 0 else { return }
        budgetStore.addMoney(to: envelope.id, amount: amount)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        showingSuccess = true
    }
}

// MARK: - Numeric Keypad

struct NumericKeypadView: View {
    @Binding var amountText: String
    @Environment(\.colorScheme) private var colorScheme

    private let keys: [[String]] = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        [".", "0", "delete"]
    ]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { key in
                        KeypadButton(key: key, colorScheme: colorScheme) {
                            handleKey(key)
                        }
                    }
                }
            }
        }
    }

    private func handleKey(_ key: String) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        switch key {
        case "delete":
            if !amountText.isEmpty {
                amountText.removeLast()
            }
        case ".":
            if !amountText.contains(".") {
                amountText += amountText.isEmpty ? "0." : "."
            }
        default:
            // Prevent more than 2 decimal places
            if let dotRange = amountText.range(of: ".") {
                let decimals = amountText[dotRange.upperBound...].count
                if decimals >= 2 { return }
            }
            // Prevent leading zeros
            if amountText == "0" && key != "." { return }
            amountText += key
        }
    }
}

struct KeypadButton: View {
    let key: String
    let colorScheme: ColorScheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if key == "delete" {
                    Image(systemName: "delete.left")
                        .font(.system(size: 22, weight: .medium))
                } else {
                    Text(key)
                        .font(.system(size: 28, weight: .medium, design: .rounded))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(BrandColors.softFill(for: colorScheme))
            )
            .foregroundColor(BrandColors.primaryText(for: colorScheme))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Add Money Success Overlay

struct AddMoneySuccessOverlay: View {
    let amount: Decimal
    let newBalance: Decimal
    let onDismiss: () -> Void
    @State private var isVisible = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundColor(BrandColors.sage)

                Text("Added!")
                    .font(Typography.formHeader)
                    .foregroundColor(BrandColors.primaryText(for: .light))

                Text(CurrencyFormat.format(amount))
                    .font(Typography.heroNumber)
                    .foregroundColor(BrandColors.cream)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(BrandColors.sage)
            )
        }
        .opacity(isVisible ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isVisible = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                onDismiss()
            }
        }
    }
}

#Preview {
    AddMoneyView(envelope: Envelope(name: "Groceries", budgetedAmount: 150, colorHex: "#4A8C6F", iconName: "cart.fill"))
        .environmentObject(BudgetStore())
}
