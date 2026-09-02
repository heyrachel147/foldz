//
//  ActivityView.swift
//  Foldz
//
//  Transaction history with date-grouped sections and filter chips
//  (All / Money in / Spending). Matches contact-sheet spec.
//

import SwiftUI

struct ActivityView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.colorScheme) private var colorScheme

    enum Filter: String, CaseIterable {
        case all = "All"
        case moneyIn = "Money in"
        case spending = "Spending"

        var icon: String {
            switch self {
            case .all: return "circle.fill"
            case .moneyIn: return "arrow.down.circle.fill"
            case .spending: return "arrow.up.circle.fill"
            }
        }
    }

    @State private var selectedFilter: Filter = .all

    var body: some View {
        VStack(spacing: 0) {
            // Filter chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Filter.allCases, id: \.self) { filter in
                        FilterChip(
                            title: filter.rawValue,
                            isSelected: selectedFilter == filter,
                            action: { selectedFilter = filter }
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }

            // Transaction list
            if groupedTransactions.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 40))
                        .foregroundColor(BrandColors.mutedText(for: colorScheme))
                    Text("No transactions yet")
                        .font(Typography.body)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                Spacer()
            } else {
                List {
                    ForEach(groupedTransactions.keys.sorted(by: >), id: \.self) { date in
                        Section {
                            ForEach(groupedTransactions[date] ?? [], id: \.id) { transaction in
                                TransactionListRow(transaction: transaction, colorScheme: colorScheme)
                            }
                        } header: {
                            Text(sectionHeader(for: date))
                                .font(Typography.label)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                .textCase(.uppercase)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 8)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .background(BrandColors.background(for: colorScheme))
        .navigationTitle("Activity")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Filtered + Grouped Transactions

    private var filteredTransactions: [Transaction] {
        budgetStore.transactions
            .filter { transaction in
                switch selectedFilter {
                case .all: return true
                case .moneyIn: return transaction.isIncome
                case .spending: return transaction.isExpense
                }
            }
            .sorted { $0.date > $1.date }
    }

    private var groupedTransactions: [Date: [Transaction]] {
        Dictionary(grouping: filteredTransactions) { transaction in
            Calendar.current.startOfDay(for: transaction.date)
        }
    }

    private func sectionHeader(for date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE, MMM d"
            return formatter.string(from: date)
        }
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typography.link)
                .foregroundColor(isSelected ? BrandColors.cream : BrandColors.primaryText(for: colorScheme))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? BrandColors.sage : BrandColors.softFill(for: colorScheme))
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Transaction List Row

struct TransactionListRow: View {
    let transaction: Transaction
    let colorScheme: ColorScheme
    @EnvironmentObject var budgetStore: BudgetStore

    private var envelopeName: String? {
        guard let envId = transaction.envelopeId else { return nil }
        return budgetStore.envelopes.first { $0.id == envId }?.name
    }

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(iconBackgroundColor.opacity(0.15))
                    .frame(width: 40, height: 40)

                Image(systemName: iconName)
                    .font(.system(size: 16))
                    .foregroundColor(iconBackgroundColor)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.note ?? (transaction.isExpense ? "Expense" : "Income"))
                    .font(Typography.envelopeName)
                    .foregroundColor(BrandColors.primaryText(for: colorScheme))
                    .lineLimit(1)

                if let envelope = envelopeName {
                    Text(envelope)
                        .font(Typography.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
            }

            Spacer()

            Text(amountText)
                .font(Typography.envelopeAmount)
                .foregroundColor(amountColor)
        }
        .padding(.vertical, 4)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    private var iconName: String {
        if transaction.isTransfer { return "arrow.left.arrow.right" }
        return transaction.isExpense ? "arrow.up.circle.fill" : "arrow.down.circle.fill"
    }

    private var iconBackgroundColor: Color {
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

#Preview {
    NavigationStack {
        ActivityView()
            .environmentObject(BudgetStore())
    }
}
