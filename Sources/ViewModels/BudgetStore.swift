import Foundation
import SwiftUI
import Combine
import UIKit

@MainActor
class BudgetStore: ObservableObject {
    @Published var envelopes: [Envelope] = []
    @Published var transactions: [Transaction] = []
    @Published var incomeRecords: [IncomeRecord] = []
    @Published var budgetPeriod: BudgetPeriod = .monthly
    @Published var periodAnchorDate: Date?
    @Published var weekStart: WeekStart = .monday
    @Published var selectedPeriod: BudgetPeriodInfo = BudgetPeriodInfo.current(period: .monthly)
    @Published var isPremium: Bool = false

    private let legacyUserDefaultsKey = "foldz_budget_data"
    private let hasRunBeforeKey = "foldz_has_run_before"
    private let migrationCompleteKey = "foldz_data_file_migration_complete"
    private let colorMigrationCompleteKey = "foldz_palette_v2_migration_complete"
    private let persistence: BudgetPersistence
    private let userDefaults: UserDefaults

    init(
        persistence: BudgetPersistence = FileBudgetPersistence(),
        userDefaults: UserDefaults = .standard
    ) {
        self.persistence = persistence
        self.userDefaults = userDefaults
        loadData()
        migrateEnvelopeColorsIfNeeded()
        generateRecurringIncome()
    }

    // MARK: - Computed Properties

    var readyToAssign: Decimal {
        let totalIncome = incomeRecords
            .filter { isInCurrentPeriod($0.date) }
            .reduce(Decimal.zero) { $0 + $1.amount }

        let totalAllocated = envelopes
            .filter { !isArchivedForCurrentPeriod($0) }
            .reduce(Decimal.zero) { $0 + $1.budgetedAmount }

        return totalIncome - totalAllocated
    }

    var totalBudgeted: Decimal {
        envelopes
            .filter { !$0.isArchived }
            .reduce(Decimal.zero) { $0 + $1.budgetedAmount }
    }

    var totalSpent: Decimal {
        transactions
            .filter { isInCurrentPeriod($0.date) && $0.isExpense }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    var totalRemaining: Decimal {
        totalBudgeted - totalSpent
    }

    // MARK: - Centralized Spending (Period-Filtered)

    /// Spent amount for a specific envelope in the current period
    func spentAmount(for envelopeId: UUID) -> Decimal {
        transactions
            .filter { $0.envelopeId == envelopeId && $0.isExpense && isInCurrentPeriod($0.date) }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    /// Remaining budget for a specific envelope in the current period
    func remainingAmount(for envelope: Envelope) -> Decimal {
        envelope.budgetedAmount - spentAmount(for: envelope.id)
    }

    // MARK: - Envelope Actions

    func createEnvelope(name: String, budgetedAmount: Decimal, colorHex: String = "#4A8C6F", iconName: String = "folder") {
        let envelope = Envelope(
            name: name,
            budgetedAmount: budgetedAmount,
            colorHex: colorHex,
            iconName: iconName
        )
        envelopes.append(envelope)

        // Success haptic
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        saveData()
    }

    private func createDefaultEnvelopes() {
        let defaults: [(String, Int, String, String)] = [
            ("Groceries", 200, "#88B04B", "cart.fill"),
            ("Transport", 100, "#5C8A99", "car.fill"),
            ("Fun", 50, "#6B5B95", "gamecontroller.fill"),
            ("Coffee", 30, "#8B5A5A", "cup.and.saucer.fill"),
            ("Dining Out", 80, "#D4A574", "fork.knife")
        ]

        for (name, amount, color, icon) in defaults {
            let envelope = Envelope(
                name: name,
                budgetedAmount: Decimal(amount),
                colorHex: color,
                iconName: icon
            )
            envelopes.append(envelope)
        }
    }

    func updateEnvelope(_ envelope: Envelope) {
        if let index = envelopes.firstIndex(where: { $0.id == envelope.id }) {
            envelopes[index] = envelope
            saveData()
        }
    }

    func addMoney(to envelopeId: UUID, amount: Decimal) {
        guard amount > 0,
              let index = envelopes.firstIndex(where: { $0.id == envelopeId }) else { return }

        envelopes[index].budgetedAmount += amount
        transactions.append(Transaction(
            envelopeId: envelopeId,
            amount: amount,
            type: .income,
            note: "Add money"
        ))

        UINotificationFeedbackGenerator().notificationOccurred(.success)
        saveData()
    }

    func deleteEnvelope(_ envelope: Envelope) {
        // Soft delete - archive instead
        var archived = envelope
        archived.isArchived = true
        updateEnvelope(archived)
    }

    func permanentlyDeleteEnvelope(_ envelope: Envelope) {
        envelopes.removeAll { $0.id == envelope.id }
        transactions.removeAll { $0.envelopeId == envelope.id }
        saveData()
    }

    // MARK: - Transaction Actions

    func addTransaction(amount: Decimal, envelopeId: UUID, note: String? = nil, date: Date = Date()) {
        let transaction = Transaction(
            envelopeId: envelopeId,
            amount: amount,
            type: .expense,
            note: note,
            date: date
        )
        transactions.append(transaction)

        // Success haptic for transaction
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        saveData()
    }

    func addTransfer(fromEnvelopeId: UUID, toEnvelopeId: UUID, amount: Decimal) {
        guard amount > 0,
              fromEnvelopeId != toEnvelopeId,
              let fromIndex = envelopes.firstIndex(where: { $0.id == fromEnvelopeId }),
              let toIndex = envelopes.firstIndex(where: { $0.id == toEnvelopeId }),
              remainingAmount(for: envelopes[fromIndex]) >= amount else { return }

        envelopes[fromIndex].budgetedAmount -= amount
        envelopes[toIndex].budgetedAmount += amount

        let fromName = envelopes[fromIndex].name
        let toName = envelopes[toIndex].name

        // Create two transactions for transfer
        let outflow = Transaction(
            envelopeId: fromEnvelopeId,
            amount: amount,
            type: .transfer,
            note: "Move to \(toName)",
            transferToEnvelopeId: toEnvelopeId
        )

        let inflow = Transaction(
            envelopeId: toEnvelopeId,
            amount: amount,
            type: .transfer,
            note: "Move from \(fromName)",
            transferToEnvelopeId: fromEnvelopeId
        )

        transactions.append(contentsOf: [outflow, inflow])
        saveData()
    }

    func addIncome(amount: Decimal, note: String? = nil, isRecurring: Bool = false, recurrenceFrequency: BudgetPeriod? = nil, recurrenceDay: Int? = nil) {
        let record = IncomeRecord(
            amount: amount,
            note: note,
            isRecurring: isRecurring,
            recurrenceFrequency: recurrenceFrequency,
            recurrenceDay: recurrenceDay
        )
        incomeRecords.append(record)

        // Success haptic for income
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        saveData()
    }

    func updateTransaction(_ transaction: Transaction) {
        if let index = transactions.firstIndex(where: { $0.id == transaction.id }) {
            transactions[index] = transaction
            saveData()
        }
    }

    func deleteTransaction(_ transaction: Transaction) {
        transactions.removeAll { $0.id == transaction.id }

        // Warning haptic for deletion
        UINotificationFeedbackGenerator().notificationOccurred(.warning)

        saveData()
    }

    func updateIncome(_ record: IncomeRecord) {
        if let index = incomeRecords.firstIndex(where: { $0.id == record.id }) {
            incomeRecords[index] = record
            saveData()
        }
    }

    func deleteIncome(_ record: IncomeRecord) {
        incomeRecords.removeAll { $0.id == record.id }
        if record.isRecurring {
            incomeRecords.removeAll { $0.recurringSourceId == record.id }
        }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        saveData()
    }

    // MARK: - Period Navigation

    func selectPreviousPeriod() {
        selectedPeriod = selectedPeriod.previous(period: budgetPeriod, anchorDate: periodAnchorDate, weekStart: weekStart)
        generateRecurringIncome()
    }

    func selectNextPeriod() {
        selectedPeriod = selectedPeriod.next(period: budgetPeriod, anchorDate: periodAnchorDate, weekStart: weekStart)
        generateRecurringIncome()
    }

    func selectCurrentPeriod() {
        selectedPeriod = BudgetPeriodInfo.current(period: budgetPeriod, anchorDate: periodAnchorDate, weekStart: weekStart)
        generateRecurringIncome()
    }

    var isCurrentPeriod: Bool {
        let current = BudgetPeriodInfo.current(period: budgetPeriod, anchorDate: periodAnchorDate, weekStart: weekStart)
        return selectedPeriod.startDate == current.startDate
    }

    func setBudgetPeriod(_ period: BudgetPeriod) {
        budgetPeriod = period
        if periodAnchorDate == nil {
            periodAnchorDate = Date()
        }
        selectedPeriod = BudgetPeriodInfo.current(period: budgetPeriod, anchorDate: periodAnchorDate, weekStart: weekStart)
        generateRecurringIncome()
        saveData()
    }

    func setWeekStart(_ start: WeekStart) {
        weekStart = start
        selectedPeriod = BudgetPeriodInfo.current(period: budgetPeriod, anchorDate: periodAnchorDate, weekStart: weekStart)
        generateRecurringIncome()
        saveData()
    }

    // MARK: - Recurring Income

    /// Auto-generate income entries for recurring income in the selected period
    func generateRecurringIncome() {
        let recurringRecords = incomeRecords.filter { $0.isRecurring }

        for record in recurringRecords {
            // Check if a generated entry already exists in the selected period
            let hasEntryInPeriod = incomeRecords.contains { entry in
                !entry.isRecurring &&
                entry.recurringSourceId == record.id &&
                isInCurrentPeriod(entry.date)
            }

            if !hasEntryInPeriod && shouldGenerateIncome(for: record) {
                // Create a generated entry with the actual target date
                let targetDate = computeTargetDate(for: record) ?? selectedPeriod.startDate
                let generatedEntry = IncomeRecord(
                    amount: record.amount,
                    note: record.note,
                    date: targetDate,
                    isRecurring: false,
                    recurringSourceId: record.id
                )
                incomeRecords.append(generatedEntry)
            }
        }

        saveData()
    }

    /// Check if a recurring income record should generate an entry in the current period
    private func shouldGenerateIncome(for record: IncomeRecord) -> Bool {
        guard let frequency = record.recurrenceFrequency else { return true }
        guard record.recurrenceDay != nil else { return true } // Legacy records without day: always generate

        let calendar = Calendar.current
        let start = selectedPeriod.startDate
        let end = selectedPeriod.endDate

        switch frequency {
        case .monthly:
            let day = record.recurrenceDay ?? 1
            // Check if any month's target day falls within [start, end]
            var check = start
            while check <= end {
                let maxDay = calendar.range(of: .day, in: .month, for: check)?.count ?? 28
                let targetDay = min(day, maxDay)
                var comps = calendar.dateComponents([.year, .month], from: check)
                comps.day = targetDay
                if let target = calendar.date(from: comps),
                   target >= start && target <= end {
                    return true
                }
                // Move to next month's 1st
                if let nextMonth = calendar.date(byAdding: .month, value: 1, to: calendar.date(from: calendar.dateComponents([.year, .month], from: check))!) {
                    check = nextMonth
                } else {
                    break
                }
            }
            return false

        case .weekly:
            let targetWeekday = record.recurrenceDay ?? calendar.component(.weekday, from: record.date)
            // Check if any occurrence of that weekday falls in [start, end]
            var check = start
            while check <= end {
                if calendar.component(.weekday, from: check) == targetWeekday {
                    return true
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: check) else { break }
                check = next
            }
            return false

        case .biweekly:
            let targetWeekday = record.recurrenceDay ?? calendar.component(.weekday, from: record.date)
            let anchorDate = record.date
            var check = start
            while check <= end {
                if calendar.component(.weekday, from: check) == targetWeekday {
                    let daysBetween = abs(calendar.dateComponents([.day], from: anchorDate, to: check).day ?? 0)
                    let weeksBetween = daysBetween / 7
                    if weeksBetween % 2 == 0 {
                        return true
                    }
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: check) else { break }
                check = next
            }
            return false
        }
    }

    /// Compute the actual target date for a recurring income entry in the current period
    private func computeTargetDate(for record: IncomeRecord) -> Date? {
        guard let frequency = record.recurrenceFrequency else { return nil }
        guard let day = record.recurrenceDay else { return nil }

        let calendar = Calendar.current
        let start = selectedPeriod.startDate
        let end = selectedPeriod.endDate

        switch frequency {
        case .monthly:
            var check = start
            while check <= end {
                let maxDay = calendar.range(of: .day, in: .month, for: check)?.count ?? 28
                let targetDay = min(day, maxDay)
                var comps = calendar.dateComponents([.year, .month], from: check)
                comps.day = targetDay
                if let target = calendar.date(from: comps),
                   target >= start && target <= end {
                    return target
                }
                if let nextMonth = calendar.date(byAdding: .month, value: 1, to: calendar.date(from: calendar.dateComponents([.year, .month], from: check))!) {
                    check = nextMonth
                } else {
                    break
                }
            }
            return nil

        case .weekly:
            let targetWeekday = day
            var check = start
            while check <= end {
                if calendar.component(.weekday, from: check) == targetWeekday {
                    return check
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: check) else { break }
                check = next
            }
            return nil

        case .biweekly:
            let targetWeekday = day
            let anchorDate = record.date
            var check = start
            while check <= end {
                if calendar.component(.weekday, from: check) == targetWeekday {
                    let daysBetween = abs(calendar.dateComponents([.day], from: anchorDate, to: check).day ?? 0)
                    let weeksBetween = daysBetween / 7
                    if weeksBetween % 2 == 0 {
                        return check
                    }
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: check) else { break }
                check = next
            }
            return nil
        }
    }

    // MARK: - Helpers

    func isInCurrentPeriod(_ date: Date) -> Bool {
        date >= selectedPeriod.startDate && date <= selectedPeriod.endDate
    }

    private func isArchivedForCurrentPeriod(_ envelope: Envelope) -> Bool {
        envelope.isArchived
    }

    // MARK: - Persistence

    private func loadData() {
        if let fileData = try? persistence.load(),
           let storedData = decodeStoredData(from: fileData) {
            apply(storedData)
            return
        }

        if let migrated = loadLegacyDataAndPersist() {
            apply(migrated)
            return
        }

        // First launch - create default envelopes
        if !userDefaults.bool(forKey: hasRunBeforeKey) {
            createDefaultEnvelopes()
            userDefaults.set(true, forKey: hasRunBeforeKey)
            saveData()
        }
    }

    private func saveData() {
        do {
            let storedData = StoredDataV2(
                envelopes: envelopes,
                transactions: transactions,
                incomeRecords: incomeRecords,
                budgetPeriod: budgetPeriod,
                periodAnchorDate: periodAnchorDate,
                weekStart: weekStart
            )
            let envelope = StoredDataEnvelope(version: StoredDataEnvelope.currentVersion, data: storedData)
            let data = try JSONEncoder().encode(envelope)
            try persistence.save(data)
        } catch {
            print("Failed to save data: \(error)")
        }
    }

    private func apply(_ storedData: StoredDataV2) {
        envelopes = storedData.envelopes
        transactions = storedData.transactions
        incomeRecords = storedData.incomeRecords
        budgetPeriod = storedData.budgetPeriod
        periodAnchorDate = storedData.periodAnchorDate
        weekStart = storedData.weekStart
        selectedPeriod = BudgetPeriodInfo.current(period: budgetPeriod, anchorDate: periodAnchorDate, weekStart: weekStart)
    }

    private func decodeStoredData(from data: Data) -> StoredDataV2? {
        let decoder = JSONDecoder()

        if let envelope = try? decoder.decode(StoredDataEnvelope.self, from: data),
           envelope.version == StoredDataEnvelope.currentVersion {
            return envelope.data
        }

        if let v2 = try? decoder.decode(StoredDataV2.self, from: data) {
            return v2
        }

        if let v1 = try? decoder.decode(StoredDataV1.self, from: data) {
            return StoredDataV2(from: v1)
        }

        return nil
    }

    private func loadLegacyDataAndPersist() -> StoredDataV2? {
        if userDefaults.bool(forKey: migrationCompleteKey) {
            return nil
        }

        guard let legacyData = userDefaults.data(forKey: legacyUserDefaultsKey),
              let decoded = decodeStoredData(from: legacyData) else {
            userDefaults.set(true, forKey: migrationCompleteKey)
            return nil
        }

        do {
            let envelope = StoredDataEnvelope(version: StoredDataEnvelope.currentVersion, data: decoded)
            let encoded = try JSONEncoder().encode(envelope)
            try persistence.save(encoded)
            userDefaults.removeObject(forKey: legacyUserDefaultsKey)
            userDefaults.set(true, forKey: migrationCompleteKey)
        } catch {
            print("Failed migrating legacy data: \(error)")
        }

        return decoded
    }

    /// One-shot migration: remap envelopes from the old 12-color palette to
    /// the new 5-color brand palette (BrandColors.categoryColors). Runs once.
    /// Strategy: match by envelope NAME (not hex) so this is robust to future
    /// hex edits. Unrecognized envelopes keep their existing color.
    private func migrateEnvelopeColorsIfNeeded() {
        guard !userDefaults.bool(forKey: colorMigrationCompleteKey) else { return }
        guard !envelopes.isEmpty else {
            // No envelopes yet — mark complete so we don't run again on first envelope creation.
            userDefaults.set(true, forKey: colorMigrationCompleteKey)
            return
        }

        // Old defaults → new brand palette. Covers the 5 seeded defaults.
        // Any envelope whose name matches one of these gets remapped.
        let remap: [String: String] = [
            "Groceries":   BrandColors.categoryColors[0], // sage
            "Transport":   BrandColors.categoryColors[1], // slate
            "Fun":         BrandColors.categoryColors[3], // plum
            "Coffee":      BrandColors.categoryColors[3], // dusty rose
            "Dining Out":  BrandColors.categoryColors[2], // terracotta
        ]

        var didChange = false
        var updated = envelopes
        for i in updated.indices {
            if let newColor = remap[updated[i].name],
               updated[i].colorHex.lowercased() != newColor.lowercased() {
                updated[i].colorHex = newColor
                didChange = true
            }
        }

        if didChange {
            envelopes = updated
            saveData()
        }

        userDefaults.set(true, forKey: colorMigrationCompleteKey)
    }
}

// MARK: - Supporting Types

struct IncomeRecord: Identifiable, Codable, Equatable {
    let id: UUID
    var amount: Decimal
    var note: String?
    var date: Date
    var isRecurring: Bool
    var recurrenceFrequency: BudgetPeriod?
    var recurrenceDay: Int?  // For monthly: day-of-month (1-28); for weekly/biweekly: weekday (1=Sun..7=Sat)
    var recurringSourceId: UUID?

    init(id: UUID = UUID(), amount: Decimal, note: String? = nil, date: Date = Date(), isRecurring: Bool = false, recurrenceFrequency: BudgetPeriod? = nil, recurrenceDay: Int? = nil, recurringSourceId: UUID? = nil) {
        self.id = id
        self.amount = amount
        self.note = note
        self.date = date
        self.isRecurring = isRecurring
        self.recurrenceFrequency = recurrenceFrequency
        self.recurrenceDay = recurrenceDay
        self.recurringSourceId = recurringSourceId
    }
}

struct StoredDataEnvelope: Codable {
    static let currentVersion = 2

    var version: Int
    var data: StoredDataV2
}

struct StoredDataV2: Codable {
    var envelopes: [Envelope]
    var transactions: [Transaction]
    var incomeRecords: [IncomeRecord]
    var budgetPeriod: BudgetPeriod
    var periodAnchorDate: Date?
    var weekStart: WeekStart

    init(
        envelopes: [Envelope],
        transactions: [Transaction],
        incomeRecords: [IncomeRecord],
        budgetPeriod: BudgetPeriod,
        periodAnchorDate: Date?,
        weekStart: WeekStart = .monday
    ) {
        self.envelopes = envelopes
        self.transactions = transactions
        self.incomeRecords = incomeRecords
        self.budgetPeriod = budgetPeriod
        self.periodAnchorDate = periodAnchorDate
        self.weekStart = weekStart
    }

    init(from v1: StoredDataV1) {
        self.envelopes = v1.envelopes
        self.transactions = v1.transactions
        self.incomeRecords = v1.incomeRecords
        self.budgetPeriod = v1.budgetPeriod
        self.periodAnchorDate = v1.periodAnchorDate
        self.weekStart = v1.weekStart ?? .monday
    }
}

struct StoredDataV1: Codable {
    var envelopes: [Envelope]
    var transactions: [Transaction]
    var incomeRecords: [IncomeRecord]
    var budgetPeriod: BudgetPeriod
    var periodAnchorDate: Date?
    var weekStart: WeekStart?
    var isPremium: Bool?
}
