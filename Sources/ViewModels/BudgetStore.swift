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
    @Published var selectedPeriod: BudgetPeriodInfo = BudgetPeriodInfo.current(period: .monthly)
    @Published var isPremium: Bool = false

    private let userDefaultsKey = "foldz_budget_data"

    init() {
        loadData()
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

    func updateEnvelope(_ envelope: Envelope) {
        if let index = envelopes.firstIndex(where: { $0.id == envelope.id }) {
            envelopes[index] = envelope
            saveData()
        }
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

    func addTransaction(amount: Decimal, envelopeId: UUID, note: String? = nil) {
        let transaction = Transaction(
            envelopeId: envelopeId,
            amount: amount,
            type: .expense,
            note: note
        )
        transactions.append(transaction)

        // Success haptic for transaction
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        saveData()
    }

    func addTransfer(fromEnvelopeId: UUID, toEnvelopeId: UUID, amount: Decimal) {
        // Create two transactions for transfer
        let outflow = Transaction(
            envelopeId: fromEnvelopeId,
            amount: amount,
            type: .transfer,
            note: "Transfer to another envelope",
            transferToEnvelopeId: toEnvelopeId
        )

        let inflow = Transaction(
            envelopeId: toEnvelopeId,
            amount: amount,
            type: .transfer,
            note: "Transfer from another envelope",
            transferToEnvelopeId: fromEnvelopeId
        )

        transactions.append(contentsOf: [outflow, inflow])
        saveData()
    }

    func addIncome(amount: Decimal, note: String? = nil) {
        let record = IncomeRecord(amount: amount, note: note)
        incomeRecords.append(record)

        // Success haptic for income
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        saveData()
    }

    func deleteTransaction(_ transaction: Transaction) {
        transactions.removeAll { $0.id == transaction.id }

        // Warning haptic for deletion
        UINotificationFeedbackGenerator().notificationOccurred(.warning)

        saveData()
    }

    // MARK: - Period Navigation

    func selectPreviousPeriod() {
        // For MVP, just showing current period
        // v1.1: implement period history navigation
    }

    func selectNextPeriod() {
        // For MVP, just showing current period
        // v1.1: implement period history navigation
    }

    // MARK: - Helpers

    private func isInCurrentPeriod(_ date: Date) -> Bool {
        date >= selectedPeriod.startDate && date <= selectedPeriod.endDate
    }

    private func isArchivedForCurrentPeriod(_ envelope: Envelope) -> Bool {
        envelope.isArchived
    }

    // MARK: - Persistence

    private func loadData() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else {
            return
        }

        do {
            let decoder = JSONDecoder()
            let storedData = try decoder.decode(StoredData.self, from: data)
            envelopes = storedData.envelopes
            transactions = storedData.transactions
            incomeRecords = storedData.incomeRecords
            budgetPeriod = storedData.budgetPeriod
            periodAnchorDate = storedData.periodAnchorDate
            isPremium = storedData.isPremium
            selectedPeriod = BudgetPeriodInfo.current(period: budgetPeriod, anchorDate: periodAnchorDate)
        } catch {
            print("Failed to load data: \(error)")
        }
    }

    private func saveData() {
        do {
            let storedData = StoredData(
                envelopes: envelopes,
                transactions: transactions,
                incomeRecords: incomeRecords,
                budgetPeriod: budgetPeriod,
                periodAnchorDate: periodAnchorDate,
                isPremium: isPremium
            )
            let encoder = JSONEncoder()
            let data = try encoder.encode(storedData)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            print("Failed to save data: \(error)")
        }
    }
}

// MARK: - Supporting Types

struct IncomeRecord: Identifiable, Codable, Equatable {
    let id: UUID
    var amount: Decimal
    var note: String?
    var date: Date

    init(id: UUID = UUID(), amount: Decimal, note: String? = nil, date: Date = Date()) {
        self.id = id
        self.amount = amount
        self.note = note
        self.date = date
    }
}

struct StoredData: Codable {
    var envelopes: [Envelope]
    var transactions: [Transaction]
    var incomeRecords: [IncomeRecord]
    var budgetPeriod: BudgetPeriod
    var periodAnchorDate: Date?
    var isPremium: Bool
}
