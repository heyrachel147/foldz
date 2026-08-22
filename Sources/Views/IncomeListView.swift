import SwiftUI

struct IncomeListView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var incomeToEdit: IncomeRecord?

    var body: some View {
        NavigationStack {
            List {
                // Recurring income sources
                if !recurringRecords.isEmpty {
                    Section("Recurring Income") {
                        ForEach(recurringRecords) { record in
                            Button {
                                incomeToEdit = record
                            } label: {
                                RecurringIncomeRow(record: record)
                            }
                        }
                        .onDelete(perform: deleteRecurring)
                    }
                }

                // Current period income
                Section("This Period") {
                    if periodIncome.isEmpty {
                        Text("No income this period")
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            .italic()
                    } else {
                        ForEach(periodIncome) { record in
                            if record.recurringSourceId != nil {
                                // Generated from recurring — not directly editable
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(CurrencyFormat.format(record.amount))
                                            .font(.body)
                                            .fontWeight(.medium)
                                        HStack(spacing: 4) {
                                            Text(record.note ?? "Income")
                                                .font(.caption)
                                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                            Text("(recurring)")
                                                .font(.caption2)
                                                .foregroundColor(.blue)
                                        }
                                    }
                                    Spacer()
                                    Text(record.date.formatted(date: .abbreviated, time: .omitted))
                                        .font(.caption)
                                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                }
                            } else {
                                // One-time income — editable
                                Button {
                                    incomeToEdit = record
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(CurrencyFormat.format(record.amount))
                                                .font(.body)
                                                .fontWeight(.medium)
                                                .foregroundColor(.primary)
                                            Text(record.note ?? "Income")
                                                .font(.caption)
                                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                        }
                                        Spacer()
                                        Text(record.date.formatted(date: .abbreviated, time: .omitted))
                                            .font(.caption)
                                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                    }
                                }
                            }
                        }
                        .onDelete(perform: deletePeriodIncome)
                    }
                }

                // Total
                Section {
                    HStack {
                        Text("Total Income")
                            .font(.body)
                            .fontWeight(.semibold)
                        Spacer()
                        Text(CurrencyFormat.format(totalPeriodIncome))
                            .font(.body)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                    }
                }
            }
            .navigationTitle("Income")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .sheet(item: $incomeToEdit) { record in
                EditIncomeView(incomeRecord: record)
                    .environmentObject(budgetStore)
            }
        }
    }

    // MARK: - Computed Properties

    private var recurringRecords: [IncomeRecord] {
        budgetStore.incomeRecords.filter { $0.isRecurring }
    }

    private var periodIncome: [IncomeRecord] {
        budgetStore.incomeRecords
            .filter { !$0.isRecurring && budgetStore.isInCurrentPeriod($0.date) }
            .sorted { $0.date > $1.date }
    }

    private var totalPeriodIncome: Decimal {
        budgetStore.incomeRecords
            .filter { budgetStore.isInCurrentPeriod($0.date) }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    // MARK: - Actions

    private func deleteRecurring(at offsets: IndexSet) {
        for index in offsets {
            let record = recurringRecords[index]
            budgetStore.deleteIncome(record)
        }
    }

    private func deletePeriodIncome(at offsets: IndexSet) {
        for index in offsets {
            let record = periodIncome[index]
            // Don't allow deleting generated recurring entries via swipe
            if record.recurringSourceId == nil {
                budgetStore.deleteIncome(record)
            }
        }
    }
}

// MARK: - Recurring Income Row

private struct RecurringIncomeRow: View {
    let record: IncomeRecord
    @Environment(\.colorScheme) private var colorScheme

    private static let weekdayNames: [Int: String] = [
        1: "Sunday", 2: "Monday", 3: "Tuesday", 4: "Wednesday",
        5: "Thursday", 6: "Friday", 7: "Saturday"
    ]

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(CurrencyFormat.format(record.amount))
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                Text(record.note ?? "Recurring Income")
                    .font(.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(frequencyLabel)
                    .font(.caption)
                    .foregroundColor(.blue)
                if let dayLabel = dayLabel {
                    Text(dayLabel)
                        .font(.caption2)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
            }
        }
    }

    private var frequencyLabel: String {
        switch record.recurrenceFrequency {
        case .monthly: return "Monthly"
        case .weekly: return "Weekly"
        case .biweekly: return "Bi-weekly"
        case .none: return "Recurring"
        }
    }

    private var dayLabel: String? {
        guard let day = record.recurrenceDay else { return nil }
        switch record.recurrenceFrequency {
        case .monthly:
            let formatter = NumberFormatter()
            formatter.numberStyle = .ordinal
            let ordinal = formatter.string(from: NSNumber(value: day)) ?? "\(day)"
            return "on the \(ordinal)"
        case .weekly, .biweekly:
            return Self.weekdayNames[day].map { "on \($0)" }
        case .none:
            return nil
        }
    }
}

#Preview {
    IncomeListView()
        .environmentObject(BudgetStore())
}
