import SwiftUI

struct EnvelopeDetailView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    let envelope: Envelope

    @State private var showingAddTransaction = false
    @State private var showingEditEnvelope = false
    @State private var showingDeleteConfirmation = false

    var body: some View {
        List {
            // Header
            Section {
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(envelope.color.opacity(0.2))
                            .frame(width: 80, height: 80)

                        Image(systemName: envelope.iconName)
                            .font(.system(size: 36))
                            .foregroundColor(envelope.color)
                    }

                    Text(envelope.name)
                        .font(.title2)
                        .fontWeight(.bold)

                    HStack(spacing: 24) {
                        VStack {
                            Text("Budget")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(formatCurrency(envelope.budgetedAmount))
                                .font(.headline)
                        }

                        VStack {
                            Text("Spent")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(formatCurrency(spentAmount))
                                .font(.headline)
                                .foregroundColor(.red)
                        }

                        VStack {
                            Text("Remaining")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(formatCurrency(remainingAmount))
                                .font(.headline)
                                .foregroundColor(remainingColor)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }

            // Progress
            Section("Progress") {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color(.systemGray5))

                        RoundedRectangle(cornerRadius: 6)
                            .fill(progressColor)
                            .frame(width: progressWidth(in: geometry.size.width))
                    }
                }
                .frame(height: 12)

                HStack {
                    Text("\(progressPercentage)% spent")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    if envelope.rolloverEnabled {
                        Label("Rollover enabled", systemImage: "arrow.triangle.2.circlepath")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }

            // Quick Actions
            Section {
                Button(action: { showingAddTransaction = true }) {
                    Label("Add Expense", systemImage: "minus.circle")
                }

                Button(action: { showingEditEnvelope = true }) {
                    Label("Edit Envelope", systemImage: "pencil")
                }
            }

            // Transactions
            Section("Transactions") {
                if filteredTransactions.isEmpty {
                    Text("No transactions yet")
                        .foregroundColor(.secondary)
                        .italic()
                } else {
                    ForEach(filteredTransactions) { transaction in
                        TransactionRow(transaction: transaction)
                    }
                    .onDelete(perform: deleteTransactions)
                }
            }

            // Danger Zone
            Section {
                Button(role: .destructive, action: { showingDeleteConfirmation = true }) {
                    Label("Delete Envelope", systemImage: "trash")
                }
            }
        }
        .navigationTitle(envelope.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddTransaction) {
            AddTransactionView(envelopeId: envelope.id)
        }
        .sheet(isPresented: $showingEditEnvelope) {
            EditEnvelopeView(envelope: envelope)
        }
        .alert("Delete Envelope?", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                budgetStore.permanentlyDeleteEnvelope(envelope)
            }
        } message: {
            Text("This will permanently delete this envelope and all its transactions. This action cannot be undone.")
        }
    }

    private var spentAmount: Decimal {
        budgetStore.transactions
            .filter { $0.envelopeId == envelope.id && $0.isExpense }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    private var remainingAmount: Decimal {
        envelope.budgetedAmount - spentAmount
    }

    private var remainingColor: Color {
        if remainingAmount < 0 {
            return .red
        } else if remainingAmount == 0 {
            return .orange
        } else {
            return .green
        }
    }

    private var progress: Decimal {
        guard envelope.budgetedAmount > 0 else { return 0 }
        return spentAmount / envelope.budgetedAmount
    }

    private var progressPercentage: Int {
        let value = NSDecimalNumber(decimal: progress).doubleValue
        return Int(min(value * 100, 100))
    }

    private func progressWidth(in width: CGFloat) -> CGFloat {
        let progressValue = NSDecimalNumber(decimal: progress).doubleValue
        return width * CGFloat(min(progressValue, 1.0))
    }

    private var progressColor: Color {
        let progressValue = NSDecimalNumber(decimal: progress).doubleValue
        if progressValue > 1.0 {
            return .red
        } else if progressValue > 0.8 {
            return .orange
        } else {
            return .green
        }
    }

    private var filteredTransactions: [Transaction] {
        budgetStore.transactions
            .filter { $0.envelopeId == envelope.id && $0.isExpense }
            .sorted { $0.date > $1.date }
    }

    private func deleteTransactions(at offsets: IndexSet) {
        for index in offsets {
            let transaction = filteredTransactions[index]
            budgetStore.deleteTransaction(transaction)
        }
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
}

struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.note ?? "Expense")
                    .font(.body)

                Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text("-\(formatCurrency(transaction.amount))")
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.red)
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
    NavigationStack {
        EnvelopeDetailView(envelope: Envelope(name: "Groceries", budgetedAmount: 500))
            .environmentObject(BudgetStore())
    }
}
