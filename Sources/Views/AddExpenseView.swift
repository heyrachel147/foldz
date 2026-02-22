import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss

    let preselectedEnvelopeId: UUID?

    @State private var amount: String = ""
    @State private var selectedEnvelopeId: UUID?
    @State private var note: String = ""
    @State private var expenseDate: Date = Date()
    @State private var showingSuccess = false

    init(preselectedEnvelopeId: UUID? = nil) {
        self.preselectedEnvelopeId = preselectedEnvelopeId
        self._selectedEnvelopeId = State(initialValue: preselectedEnvelopeId)
    }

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

                    DatePicker("Date", selection: $expenseDate, in: ...Date(), displayedComponents: .date)
                }

                Section("Note (optional)") {
                    TextField("What was this for?", text: $note)
                }

                if let envelope = selectedEnvelope {
                    Section {
                        HStack {
                            Text("Available:")
                            Spacer()
                            Text(CurrencyFormat.format(envelope.budgetedAmount - spentInEnvelope))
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
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveExpense()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canPay)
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
        return budgetStore.spentAmount(for: envelope.id)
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

        budgetStore.addTransaction(amount: expenseAmount, envelopeId: envelopeId, note: note.isEmpty ? nil : note, date: expenseDate)

        // Dismiss after success animation completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            dismiss()
        }
    }

}

#Preview {
    AddExpenseView()
        .environmentObject(BudgetStore())
}
