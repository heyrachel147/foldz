import SwiftUI

struct EnvelopeDetailView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    let envelope: Envelope

    @EnvironmentObject var onboardingManager: OnboardingManager
    @Environment(\.colorScheme) private var colorScheme
    @State private var showingAddTransaction = false
    @State private var showingEditEnvelope = false
    @State private var showingDeleteConfirmation = false
    @State private var transactionToEdit: Transaction?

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
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            Text(CurrencyFormat.format(envelope.budgetedAmount))
                                .font(.headline)
                        }

                        VStack {
                            Text("Spent")
                                .font(.caption)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            Text(CurrencyFormat.format(spentAmount))
                                .font(.headline)
                                .foregroundColor(.red)
                        }

                        VStack {
                            Text("Remaining")
                                .font(.caption)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            Text(CurrencyFormat.format(remainingAmount))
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
                            .fill(BrandColors.dividerColor(for: colorScheme))

                        RoundedRectangle(cornerRadius: 6)
                            .fill(progressColor)
                            .frame(width: progressWidth(in: geometry.size.width))
                    }
                }
                .frame(height: 12)

                HStack {
                    Text("\(progressPercentage)% spent")
                        .font(.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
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
                if !filteredTransactions.isEmpty && onboardingManager.shouldShowEditTransactionHint {
                    OnboardingHintCard(
                        icon: "pencil.circle.fill",
                        text: "Tap any transaction to edit it",
                        tintColor: .green,
                        onDismiss: { onboardingManager.dismissEditTransactionHint() }
                    )
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }

                if filteredTransactions.isEmpty {
                    Text("No transactions yet")
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        .italic()
                } else {
                    ForEach(filteredTransactions) { transaction in
                        Button {
                            transactionToEdit = transaction
                            if !onboardingManager.editTransactionHintDismissed {
                                onboardingManager.dismissEditTransactionHint()
                            }
                        } label: {
                            TransactionRow(transaction: transaction)
                        }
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
            AddExpenseView(preselectedEnvelopeId: envelope.id)
                .environmentObject(budgetStore)
        }
        .sheet(isPresented: $showingEditEnvelope) {
            EditEnvelopeView(envelope: envelope)
        }
        .sheet(item: $transactionToEdit) { transaction in
            EditTransactionView(transaction: transaction)
                .environmentObject(budgetStore)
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
        budgetStore.spentAmount(for: envelope.id)
    }

    private var remainingAmount: Decimal {
        budgetStore.remainingAmount(for: envelope)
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
        if progressValue >= 1.0 { return envelope.color.opacity(0.4) }
        return envelope.color
    }

    private var filteredTransactions: [Transaction] {
        budgetStore.transactions
            .filter { $0.envelopeId == envelope.id && $0.isExpense && budgetStore.isInCurrentPeriod($0.date) }
            .sorted { $0.date > $1.date }
    }

    private func deleteTransactions(at offsets: IndexSet) {
        for index in offsets {
            let transaction = filteredTransactions[index]
            budgetStore.deleteTransaction(transaction)
        }
    }

}

struct TransactionRow: View {
    let transaction: Transaction
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.note ?? "Expense")
                    .font(.body)
                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }

            Spacer()

            Text("-\(CurrencyFormat.format(transaction.amount))")
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.red)
        }
    }
}

#Preview {
    NavigationStack {
        EnvelopeDetailView(envelope: Envelope(name: "Groceries", budgetedAmount: 500))
            .environmentObject(BudgetStore())
    }
}
