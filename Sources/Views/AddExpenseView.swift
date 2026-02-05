import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss

    @State private var amount: String = ""
    @State private var selectedEnvelopeId: UUID?
    @State private var note: String = ""
    @State private var showingSuccess = false

    private let quickAmounts: [Decimal] = [5, 10, 20, 50]

    var body: some View {
        NavigationStack {
            Form {
                Section("Expense Details") {
                    HStack {
                        Text("$")
                        TextField("Amount", text: $amount)
                            .keyboardType(.decimalPad)
                    }

                    // Quick amount buttons
                    HStack(spacing: 12) {
                        ForEach(quickAmounts, id: \.self) { quickAmount in
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                amount = String(describing: quickAmount)
                            } label: {
                                Text("$\(quickAmount)")
                                    .font(.system(size: 14, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(amount == String(describing: quickAmount) ? Color.green.opacity(0.2) : Color.gray.opacity(0.1))
                                    )
                                    .foregroundColor(amount == String(describing: quickAmount) ? .green : .primary)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    Picker("Envelope", selection: $selectedEnvelopeId) {
                        Text("Select envelope").tag(nil as UUID?)
                        ForEach(activeEnvelopes) { envelope in
                            HStack {
                                Image(systemName: envelope.iconName)
                                    .foregroundColor(envelope.color)
                                Text(envelope.name)
                            }
                            .tag(envelope.id as UUID?)
                        }
                    }
                }

                Section("Note (optional)") {
                    TextField("What was this for?", text: $note)
                }

                if let envelope = selectedEnvelope {
                    Section {
                        HStack {
                            Text("Available:")
                            Spacer()
                            Text(formatCurrency(envelope.budgetedAmount - spentInEnvelope))
                                .foregroundColor(availableColor)
                        }
                    }
                }

                // Swipe-to-pay section with cash animation
                if canPay {
                    Section {
                        VStack(spacing: 16) {
                            ZStack {
                                // Cash bills animation
                                CashAnimationView(amount: decimalAmount)
                                    .frame(height: 60)

                                // Amount display
                                VStack(spacing: 4) {
                                    Spacer()
                                    HStack {
                                        Text("💵")
                                            .font(.system(size: 32))
                                        Text(formatCurrency(decimalAmount))
                                            .font(.system(size: 28, weight: .bold))
                                            .foregroundColor(.green)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(.systemBackground))
                                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                                    )
                                }
                            }
                            .frame(height: 100)

                            SwipeToPayButton(amount: decimalAmount) {
                                saveExpense()
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        dismiss()
                    }
                }
            }
            .overlay {
                SuccessOverlay(message: "Payment Confirmed!", isShowing: $showingSuccess)
            }
        }
    }

    private var activeEnvelopes: [Envelope] {
        budgetStore.envelopes.filter { !$0.isArchived }
    }

    private var selectedEnvelope: Envelope? {
        guard let id = selectedEnvelopeId else { return nil }
        return budgetStore.envelopes.first { $0.id == id }
    }

    private var spentInEnvelope: Decimal {
        guard let envelope = selectedEnvelope else { return 0 }
        return budgetStore.transactions
            .filter { $0.envelopeId == envelope.id && $0.isExpense }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    private var availableColor: Color {
        let available = (selectedEnvelope?.budgetedAmount ?? 0) - spentInEnvelope
        if available < 0 {
            return .red
        } else if available == 0 {
            return .orange
        } else {
            return .green
        }
    }

    private var decimalAmount: Decimal {
        Decimal(string: amount) ?? 0
    }

    private var canPay: Bool {
        !amount.isEmpty && selectedEnvelopeId != nil && decimalAmount > 0
    }

    private func saveExpense() {
        guard let expenseAmount = Decimal(string: amount),
              let envelopeId = selectedEnvelopeId else { return }

        // Show success animation
        showingSuccess = true

        budgetStore.addTransaction(amount: expenseAmount, envelopeId: envelopeId, note: note.isEmpty ? nil : note)

        // Dismiss after success animation completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            dismiss()
        }
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
}

#Preview {
    AddExpenseView()
        .environmentObject(BudgetStore())
}
