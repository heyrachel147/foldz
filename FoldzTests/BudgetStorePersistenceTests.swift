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
}
