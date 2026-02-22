import SwiftUI

struct EditTransactionView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss

    let transaction: Transaction

    @State private var amount: String
    @State private var note: String
    @State private var date: Date

    init(transaction: Transaction) {
        self.transaction = transaction
        self._amount = State(initialValue: "\(transaction.amount)")
        self._note = State(initialValue: transaction.note ?? "")
        self._date = State(initialValue: transaction.date)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    HStack {
                        Text("$")
                        TextField("Amount", text: $amount)
                            .keyboardType(.decimalPad)
                    }
                }

                Section("Note") {
                    TextField("Note (optional)", text: $note)
                }

                Section("Date") {
                    DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date)
                }
            }
            .navigationTitle("Edit Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .disabled(amount.isEmpty)
                }
            }
        }
    }

    private func saveChanges() {
        guard let newAmount = Decimal(string: amount), newAmount > 0 else { return }
        var updated = transaction
        updated.amount = newAmount
        updated.note = note.isEmpty ? nil : note
        updated.date = date
        budgetStore.updateTransaction(updated)
        dismiss()
    }
}
