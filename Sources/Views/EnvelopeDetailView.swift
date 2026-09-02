//
//  EnvelopeDetailView.swift
//  Foldz
//
//  Redesigned envelope detail screen matching contact-sheet spec:
//  - Large icon header with envelope name + color
//  - Progress bar with remaining / budgeted
//  - "Resets in X days" / "X days left" label
//  - Recent activity list
//  - "Add money" CTA
//

import SwiftUI

struct EnvelopeDetailView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var onboardingManager: OnboardingManager
    let envelope: Envelope

    @Environment(\.colorScheme) private var colorScheme
    @State private var showingAddMoney = false
    @State private var showingAddExpense = false
    @State private var showingEditEnvelope = false
    @State private var showingDeleteConfirmation = false
    @State private var transactionToEdit: Transaction?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header card
                headerCard
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Progress section
                progressSection
                    .padding(.horizontal, 16)

                // Quick actions
                quickActions
                    .padding(.horizontal, 16)

                // Recent activity
                recentActivity
                    .padding(.horizontal, 16)

                // Danger zone
                dangerZone
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
            }
        }
        .background(BrandColors.background(for: colorScheme))
        .navigationTitle(currentEnvelope.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddMoney) {
            AddMoneyView(envelope: currentEnvelope)
                .environmentObject(budgetStore)
        }
        .sheet(isPresented: $showingAddExpense) {
            AddExpenseView(preselectedEnvelopeId: currentEnvelope.id)
                .environmentObject(budgetStore)
        }
        .sheet(isPresented: $showingEditEnvelope) {
            EditEnvelopeView(envelope: currentEnvelope)
                .environmentObject(budgetStore)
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

    // MARK: - Header Card

    private var headerCard: some View {
        VStack(spacing: 16) {
            // Icon
            ZStack {
                EnvelopeGlyph(color: Color(hex: currentEnvelope.colorHex) ?? BrandColors.sage, iconName: currentEnvelope.iconName)
                    .frame(width: 86, height: 64)
            }

            // Envelope name
            Text(currentEnvelope.name)
                .font(Typography.formHeader)
                .foregroundColor(BrandColors.primaryText(for: colorScheme))

            // Period label
            Text(currentEnvelope.periodLabel(for: budgetStore.budgetPeriod))
                .font(Typography.caption)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(BrandColors.softFill(for: colorScheme))
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(BrandColors.card(for: colorScheme))
                .shadow(color: (Color(hex: currentEnvelope.colorHex) ?? BrandColors.sage).opacity(0.15), radius: 8, y: 4)
        )
    }

    // MARK: - Progress Section

    private var progressSection: some View {
        VStack(spacing: 12) {
            // Amounts row
            HStack(spacing: 0) {
                VStack(spacing: 4) {
                    Text("Left")
                        .font(Typography.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    Text(CurrencyFormat.format(remainingAmount))
                        .font(Typography.heroNumber)
                        .foregroundColor(remainingColor)
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .frame(height: 40)
                    .background(BrandColors.dividerColor(for: colorScheme))

                VStack(spacing: 4) {
                    Text("Budget")
                        .font(Typography.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    Text(CurrencyFormat.format(currentEnvelope.budgetedAmount))
                        .font(Typography.heroNumber)
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .frame(height: 40)
                    .background(BrandColors.dividerColor(for: colorScheme))

                VStack(spacing: 4) {
                    Text("Spent")
                        .font(Typography.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    Text(CurrencyFormat.format(spentAmount))
                        .font(Typography.heroNumber)
                        .foregroundColor(BrandColors.overBudget)
                }
                .frame(maxWidth: .infinity)
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(BrandColors.dividerColor(for: colorScheme))
                        .frame(height: 12)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(progressColor)
                        .frame(width: geometry.size.width * CGFloat(min(usagePercent, 1.0)), height: 12)
                }
            }
            .frame(height: 12)

            // Days left / resets label
            HStack {
                if currentEnvelope.rolloverEnabled {
                    Label("Rollover enabled", systemImage: "arrow.triangle.2.circlepath")
                        .font(Typography.caption)
                        .foregroundColor(BrandColors.sage)
                }

                Spacer()

                Text(resetLabel)
                    .font(Typography.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(BrandColors.card(for: colorScheme))
        )
    }

    // MARK: - Quick Actions

    private var quickActions: some View {
        HStack(spacing: 12) {
            Button {
                showingAddExpense = true
            } label: {
                HStack {
                    Image(systemName: "minus.circle.fill")
                    Text("Log spend")
                }
                .font(Typography.cta)
                .frame(maxWidth: .infinity)
                .padding()
                .background(BrandColors.sage)
                .foregroundColor(BrandColors.cream)
                .cornerRadius(12)
            }

            Button {
                showingAddMoney = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add money")
                }
                .font(Typography.cta)
                .frame(maxWidth: .infinity)
                .padding()
                .background(BrandColors.softFill(for: colorScheme))
                .foregroundColor(BrandColors.sage)
                .cornerRadius(12)
            }
        }
    }

    // MARK: - Recent Activity

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent activity")
                .font(Typography.label)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                .textCase(.uppercase)

            if filteredTransactions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "tray")
                        .font(.system(size: 32))
                        .foregroundColor(BrandColors.mutedText(for: colorScheme))
                    Text("No transactions yet")
                        .font(Typography.body)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                VStack(spacing: 0) {
                    ForEach(filteredTransactions.prefix(10)) { transaction in
                        Button {
                            transactionToEdit = transaction
                        } label: {
                            TransactionActivityRow(transaction: transaction, colorScheme: colorScheme)
                        }
                        .buttonStyle(.plain)

                        if transaction.id != filteredTransactions.prefix(10).last?.id {
                            Divider()
                                .background(BrandColors.dividerColor(for: colorScheme))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(BrandColors.card(for: colorScheme))
                )
            }
        }
    }

    // MARK: - Danger Zone

    private var dangerZone: some View {
        Button(role: .destructive) {
            showingDeleteConfirmation = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Delete envelope")
            }
            .font(Typography.body)
            .foregroundColor(BrandColors.overBudget)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(BrandColors.overBudget.opacity(0.3), lineWidth: 1)
            )
        }
    }

    // MARK: - Computed Properties

    private var spentAmount: Decimal {
        budgetStore.spentAmount(for: currentEnvelope.id)
    }

    private var remainingAmount: Decimal {
        budgetStore.remainingAmount(for: currentEnvelope)
    }

    private var usagePercent: Double {
        guard currentEnvelope.budgetedAmount > 0 else { return 0 }
        let spent = Double(truncating: spentAmount as NSNumber)
        let budget = Double(truncating: currentEnvelope.budgetedAmount as NSNumber)
        return spent / budget
    }

    private var remainingColor: Color {
        if usagePercent >= 1.0 { return BrandColors.overBudget }
        if usagePercent > 0.9 { return BrandColors.edge }
        if usagePercent > 0.6 { return BrandColors.caution }
        return BrandColors.safe
    }

    private var progressColor: Color {
        if usagePercent >= 1.0 {
            return (Color(hex: currentEnvelope.colorHex) ?? BrandColors.sage).opacity(0.4)
        }
        return Color(hex: currentEnvelope.colorHex) ?? BrandColors.sage
    }

    private var resetLabel: String {
        let daysLeft = currentEnvelope.daysUntilReset(for: budgetStore.budgetPeriod, selectedPeriod: budgetStore.selectedPeriod)
        if daysLeft == 1 {
            return "Resets tomorrow"
        } else if daysLeft <= 7 {
            return "Resets in \(daysLeft) days"
        } else {
            return "Resets in \(daysLeft) days"
        }
    }

    private var filteredTransactions: [Transaction] {
        budgetStore.transactions
            .filter { $0.envelopeId == envelope.id && budgetStore.isInCurrentPeriod($0.date) }
            .sorted { $0.date > $1.date }
    }

    private var currentEnvelope: Envelope {
        budgetStore.envelopes.first { $0.id == envelope.id } ?? envelope
    }
}

// MARK: - Transaction Activity Row

struct TransactionActivityRow: View {
    let transaction: Transaction
    let colorScheme: ColorScheme

    var body: some View {
        HStack(spacing: 12) {
            // Direction icon
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 40, height: 40)

                Image(systemName: iconName)
                    .font(.system(size: 16))
                    .foregroundColor(iconColor)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.note ?? (transaction.isExpense ? "Expense" : "Income"))
                    .font(Typography.envelopeName)
                    .foregroundColor(BrandColors.primaryText(for: colorScheme))
                    .lineLimit(1)

                Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                    .font(Typography.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }

            Spacer()

            Text(amountText)
                .font(Typography.envelopeAmount)
                .foregroundColor(amountColor)
        }
        .padding(.vertical, 12)
    }

    private var iconName: String {
        if transaction.isTransfer { return "arrow.left.arrow.right" }
        return transaction.isExpense ? "arrow.up.circle.fill" : "arrow.down.circle.fill"
    }

    private var iconColor: Color {
        if transaction.isTransfer { return BrandColors.secondaryText(for: colorScheme) }
        return transaction.isExpense ? BrandColors.overBudget : BrandColors.safe
    }

    private var amountText: String {
        let prefix: String
        if transaction.isTransfer {
            prefix = transaction.note?.hasPrefix("Move to ") == true ? "-" : "+"
        } else {
            prefix = transaction.isExpense ? "-" : "+"
        }
        return "\(prefix)\(CurrencyFormat.format(transaction.amount))"
    }

    private var amountColor: Color {
        if transaction.isTransfer { return BrandColors.primaryText(for: colorScheme) }
        return transaction.isExpense ? BrandColors.overBudget : BrandColors.safe
    }
}

// MARK: - Envelope Period Helpers

extension Envelope {
    /// Human-readable period label (e.g., "Weekly", "Monthly").
    /// Uses the provided BudgetPeriod — call as `envelope.periodLabel(for: budgetStore.budgetPeriod)`
    func periodLabel(for period: BudgetPeriod) -> String {
        switch period {
        case .weekly: return "Weekly"
        case .biweekly: return "Every two weeks"
        case .monthly: return "Monthly"
        }
    }

    /// Days until this envelope's period resets.
    /// Uses the provided BudgetPeriod and selectedPeriod from BudgetStore.
    func daysUntilReset(for period: BudgetPeriod, selectedPeriod: BudgetPeriodInfo) -> Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: Date(), to: selectedPeriod.endDate).day ?? 0
        return max(1, days)
    }
}

#Preview {
    NavigationStack {
        EnvelopeDetailView(envelope: Envelope(name: "Groceries", budgetedAmount: 150, colorHex: "#4A8C6F", iconName: "cart.fill"))
            .environmentObject(BudgetStore())
            .environmentObject(OnboardingManager())
    }
}
