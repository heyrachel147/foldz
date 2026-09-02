import SwiftUI

struct AddIncomeView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme
    var onSaved: () -> Void = {}

    @State private var amount: String = ""
    @State private var note: String = ""
    @State private var isRecurring: Bool = false
    @State private var recurrenceFrequency: BudgetPeriod = .monthly
    @State private var recurrenceDayOfMonth: Int = min(Calendar.current.component(.day, from: Date()), 28)
    @State private var recurrenceWeekday: Int = Calendar.current.component(.weekday, from: Date())

    private static let weekdayNames: [(Int, String)] = [
        (2, "Monday"), (3, "Tuesday"), (4, "Wednesday"),
        (5, "Thursday"), (6, "Friday"), (7, "Saturday"), (1, "Sunday")
    ]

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

                Section("Recurring") {
                    Toggle("Repeat this income", isOn: $isRecurring)

                    if isRecurring {
                        Picker("Frequency", selection: $recurrenceFrequency) {
                            ForEach(BudgetPeriod.allCases, id: \.self) { period in
                                Text(period.displayName).tag(period)
                            }
                        }

                        switch recurrenceFrequency {
                        case .monthly:
                            Picker("Day of month", selection: $recurrenceDayOfMonth) {
                                ForEach(1...28, id: \.self) { day in
                                    Text(ordinalDay(day)).tag(day)
                                }
                            }
                        case .weekly, .biweekly:
                            Picker("Day of week", selection: $recurrenceWeekday) {
                                ForEach(Self.weekdayNames, id: \.0) { weekday, name in
                                    Text(name).tag(weekday)
                                }
                            }
                        }
                    }
                }

                Section {
                    if isRecurring {
                        Text(helperText)
                            .font(.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    } else {
                        Text("This income will be added to \"\(budgetStore.selectedPeriod.displayName)\" where you can allocate it to your envelopes.")
                            .font(.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    }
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

    private var helperText: String {
        switch recurrenceFrequency {
        case .monthly:
            return "This income will arrive on the \(ordinalDay(recurrenceDayOfMonth)) of each month."
        case .weekly:
            let dayName = Self.weekdayNames.first(where: { $0.0 == recurrenceWeekday })?.1 ?? "Monday"
            return "This income will arrive every \(dayName)."
        case .biweekly:
            let dayName = Self.weekdayNames.first(where: { $0.0 == recurrenceWeekday })?.1 ?? "Monday"
            return "This income will arrive every other \(dayName)."
        }
    }

    private func ordinalDay(_ day: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        return formatter.string(from: NSNumber(value: day)) ?? "\(day)"
    }

    private func addIncome() {
        guard let incomeAmount = Decimal(string: amount) else { return }

        let day: Int?
        if isRecurring {
            switch recurrenceFrequency {
            case .monthly:
                day = recurrenceDayOfMonth
            case .weekly, .biweekly:
                day = recurrenceWeekday
            }
        } else {
            day = nil
        }

        budgetStore.addIncome(
            amount: incomeAmount,
            note: note.isEmpty ? nil : note,
            isRecurring: isRecurring,
            recurrenceFrequency: isRecurring ? recurrenceFrequency : nil,
            recurrenceDay: day
        )
        onSaved()
        dismiss()
    }
}

#Preview {
    AddIncomeView()
        .environmentObject(BudgetStore())
}
