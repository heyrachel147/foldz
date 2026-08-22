import SwiftUI

struct EditIncomeView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss

    let incomeRecord: IncomeRecord

    @State private var amount: String
    @State private var note: String
    @State private var recurrenceFrequency: BudgetPeriod
    @State private var recurrenceDayOfMonth: Int
    @State private var recurrenceWeekday: Int

    private static let weekdayNames: [(Int, String)] = [
        (2, "Monday"), (3, "Tuesday"), (4, "Wednesday"),
        (5, "Thursday"), (6, "Friday"), (7, "Saturday"), (1, "Sunday")
    ]

    init(incomeRecord: IncomeRecord) {
        self.incomeRecord = incomeRecord
        self._amount = State(initialValue: "\(incomeRecord.amount)")
        self._note = State(initialValue: incomeRecord.note ?? "")
        self._recurrenceFrequency = State(initialValue: incomeRecord.recurrenceFrequency ?? .monthly)
        self._recurrenceDayOfMonth = State(initialValue: incomeRecord.recurrenceDay ?? min(Calendar.current.component(.day, from: Date()), 28))
        self._recurrenceWeekday = State(initialValue: incomeRecord.recurrenceDay ?? Calendar.current.component(.weekday, from: Date()))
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

                if incomeRecord.isRecurring {
                    Section("Recurring") {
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

                    Section {
                        Text(helperText)
                            .font(.caption)
                            .foregroundColor(BrandColors.sageMid)
                    }
                }
            }
            .navigationTitle("Edit Income")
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

    private func saveChanges() {
        guard let newAmount = Decimal(string: amount), newAmount > 0 else { return }
        var updated = incomeRecord
        updated.amount = newAmount
        updated.note = note.isEmpty ? nil : note

        if incomeRecord.isRecurring {
            updated.recurrenceFrequency = recurrenceFrequency
            switch recurrenceFrequency {
            case .monthly:
                updated.recurrenceDay = recurrenceDayOfMonth
            case .weekly, .biweekly:
                updated.recurrenceDay = recurrenceWeekday
            }
        }

        budgetStore.updateIncome(updated)
        dismiss()
    }
}
