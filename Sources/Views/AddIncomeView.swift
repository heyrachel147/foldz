import SwiftUI

struct AddIncomeView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss

    @State private var amount: String = ""
    @State private var note: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Income Details") {
                    HStack {
                        Text("$")
                        TextField("Amount", text: $amount)
                            .keyboardType(.decimalPad)
                    }

                    TextField("Note (optional)", text: $note)
                }

                Section {
                    Text("This income will be added to \"Ready to Assign\" where you can allocate it to your envelopes.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Add Income")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addIncome()
                    }
                    .fontWeight(.semibold)
                    .disabled(amount.isEmpty)
                }
            }
        }
    }

    private func addIncome() {
        guard let incomeAmount = Decimal(string: amount) else { return }
        budgetStore.addIncome(amount: incomeAmount, note: note.isEmpty ? nil : note)
        dismiss()
    }
}

#Preview {
    AddIncomeView()
        .environmentObject(BudgetStore())
}
