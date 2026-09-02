import XCTest
@testable import Foldz

private final class InMemoryBudgetPersistence: BudgetPersistence {
    var data: Data?

    init(data: Data? = nil) {
        self.data = data
    }

    func load() throws -> Data? {
        data
    }

    func save(_ data: Data) throws {
        self.data = data
    }
}

@MainActor
final class BudgetStorePersistenceTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        let suiteName = "FoldzTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    func testMigratesLegacyUserDefaultsPayloadToFilePersistence() throws {
        let defaults = makeDefaults()
        let persistence = InMemoryBudgetPersistence()

        let legacy = StoredDataV1(
            envelopes: [Envelope(name: "Legacy", budgetedAmount: 123)],
            transactions: [],
            incomeRecords: [],
            budgetPeriod: .monthly,
            periodAnchorDate: nil,
            weekStart: nil,
            isPremium: true
        )
        let legacyData = try JSONEncoder().encode(legacy)
        defaults.set(legacyData, forKey: "foldz_budget_data")

        let store = BudgetStore(persistence: persistence, userDefaults: defaults)

        XCTAssertEqual(store.envelopes.count, 1)
        XCTAssertEqual(store.envelopes.first?.name, "Legacy")
        XCTAssertNil(defaults.data(forKey: "foldz_budget_data"))
        XCTAssertNotNil(persistence.data)
    }

    func testInvalidPersistedPayloadFallsBackWithoutCrash() {
        let defaults = makeDefaults()
        let persistence = InMemoryBudgetPersistence(data: Data("not-json".utf8))

        let store = BudgetStore(persistence: persistence, userDefaults: defaults)

        XCTAssertFalse(store.envelopes.isEmpty)
    }

    func testPremiumFlagIsNotPersistedInData() throws {
        let defaults = makeDefaults()
        defaults.set(true, forKey: "foldz_has_run_before")
        let persistence = InMemoryBudgetPersistence()

        let store = BudgetStore(persistence: persistence, userDefaults: defaults)
        store.isPremium = true
        store.createEnvelope(name: "Test", budgetedAmount: 20)

        let encoded = try XCTUnwrap(persistence.data)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        let dataDict = try XCTUnwrap(object["data"] as? [String: Any])

        XCTAssertNil(dataDict["isPremium"])

        let reloaded = BudgetStore(persistence: persistence, userDefaults: defaults)
        XCTAssertFalse(reloaded.isPremium)
    }

    func testAddMoneyRaisesEnvelopeBudgetAndRecordsActivity() throws {
        let defaults = makeDefaults()
        defaults.set(true, forKey: "foldz_has_run_before")
        let persistence = InMemoryBudgetPersistence()
        let store = BudgetStore(persistence: persistence, userDefaults: defaults)
        store.createEnvelope(name: "Groceries", budgetedAmount: 120)
        let envelope = try XCTUnwrap(store.envelopes.first)

        store.addMoney(to: envelope.id, amount: 50)

        XCTAssertEqual(store.envelopes.first?.budgetedAmount, 170)
        XCTAssertEqual(store.remainingAmount(for: try XCTUnwrap(store.envelopes.first)), 170)
        XCTAssertEqual(store.transactions.last?.type, .income)
        XCTAssertEqual(store.transactions.last?.note, "Add money")
    }

    func testAddTransferMovesBudgetBetweenEnvelopes() throws {
        let defaults = makeDefaults()
        defaults.set(true, forKey: "foldz_has_run_before")
        let persistence = InMemoryBudgetPersistence()
        let store = BudgetStore(persistence: persistence, userDefaults: defaults)
        store.createEnvelope(name: "Groceries", budgetedAmount: 120)
        store.createEnvelope(name: "Eating out", budgetedAmount: 60)
        let groceries = try XCTUnwrap(store.envelopes.first)
        let eatingOut = try XCTUnwrap(store.envelopes.dropFirst().first)

        store.addTransfer(fromEnvelopeId: groceries.id, toEnvelopeId: eatingOut.id, amount: 25)

        XCTAssertEqual(store.envelopes.first?.budgetedAmount, 95)
        XCTAssertEqual(store.envelopes.dropFirst().first?.budgetedAmount, 85)
        XCTAssertEqual(store.transactions.suffix(2).map(\.type), [.transfer, .transfer])
    }
}
