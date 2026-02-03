import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss

    @State private var amount: String = ""
    @State private var selectedEnvelopeId: UUID?
    @State private var note: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Expense Details") {
                    HStack {
                        Text("$")
                        TextField("Amount", text: $amount)
                            .keyboardType(.decimalPad)
                    }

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
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveExpense()
                    }
                    .fontWeight(.semibold)
                    .disabled(amount.isEmpty || selectedEnvelopeId == nil)
                }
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

    private func saveExpense() {
        guard let expenseAmount = Decimal(string: amount),
              let envelopeId = selectedEnvelopeId else { return }
        budgetStore.addTransaction(amount: expenseAmount, envelopeId: envelopeId, note: note.isEmpty ? nil : note)
        dismiss()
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
