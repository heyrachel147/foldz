import SwiftUI

struct AddTransactionView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss

    let envelopeId: UUID?

    @State private var amount: String = ""
    @State private var selectedEnvelopeId: UUID?
    @State private var note: String = ""
    @State private var transactionType: TransactionType = .expense

    var body: some View {
        NavigationStack {
            Form {
                Section("Transaction") {
                    Picker("Type", selection: $transactionType) {
                        Text("Expense").tag(TransactionType.expense)
                        Text("Transfer").tag(TransactionType.transfer)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Details") {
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
            }
            .navigationTitle("Add Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTransaction()
                    }
                    .fontWeight(.semibold)
                    .disabled(amount.isEmpty || selectedEnvelopeId == nil)
                }
            }
            .onAppear {
                if let envelopeId = envelopeId {
                    selectedEnvelopeId = envelopeId
                }
            }
        }
    }

    private var activeEnvelopes: [Envelope] {
        budgetStore.envelopes.filter { !$0.isArchived }
    }

    private func saveTransaction() {
        guard let transactionAmount = Decimal(string: amount),
              let envelopeId = selectedEnvelopeId else { return }

        switch transactionType {
        case .expense:
            budgetStore.addTransaction(
                amount: transactionAmount,
                envelopeId: envelopeId,
                note: note.isEmpty ? nil : note
            )
        case .transfer:
            // For transfers, we'd need a second envelope picker
            // For MVP, skip transfers from this screen
            break
        case .income:
            budgetStore.addIncome(
                amount: transactionAmount,
                note: note.isEmpty ? nil : note
            )
        }

        dismiss()
    }
}

#Preview {
    AddTransactionView(envelopeId: nil)
        .environmentObject(BudgetStore())
}
