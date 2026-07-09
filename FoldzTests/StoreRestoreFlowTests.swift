import XCTest
@testable import Foldz

private enum RestoreTestError: Error {
    case syncFailed
}

@MainActor
final class StoreRestoreFlowTests: XCTestCase {
    func testUpdateSubscriptionStatusSetsPremiumForMatchingEntitlement() async {
        let manager = StoreManager(
            syncAppStore: {},
            entitlementSource: {
                [
                    EntitlementSnapshot(
                        productID: "com.foldz.monthly",
                        productType: .autoRenewable,
                        revocationDate: nil
                    )
                ]
            },
            autoLoad: false
        )

        await manager.updateSubscriptionStatus()
        XCTAssertTrue(manager.isPremium)
    }

    func testRestoreReturnsRestoredWhenPremiumBecomesActive() async {
        var callCount = 0
        let manager = StoreManager(
            syncAppStore: {},
            entitlementSource: {
                callCount += 1
                if callCount == 1 {
                    return []
                }
                return [
                    EntitlementSnapshot(
                        productID: "com.foldz.yearly",
                        productType: .autoRenewable,
                        revocationDate: nil
                    )
                ]
            },
            autoLoad: false
        )

        await manager.updateSubscriptionStatus()
        XCTAssertFalse(manager.isPremium)

        let outcome = await manager.restorePurchases()
        XCTAssertEqual(outcome, .restored)
        XCTAssertTrue(manager.isPremium)
    }

    func testRestoreReturnsNothingToRestoreWhenStillInactive() async {
        let manager = StoreManager(
            syncAppStore: {},
            entitlementSource: { [] },
            autoLoad: false
        )

        await manager.updateSubscriptionStatus()
        XCTAssertFalse(manager.isPremium)

        let outcome = await manager.restorePurchases()
        XCTAssertEqual(outcome, .nothingToRestore)
        XCTAssertFalse(manager.isPremium)
    }

    func testRestoreReturnsFailedWhenSyncThrows() async {
        let manager = StoreManager(
            syncAppStore: { throw RestoreTestError.syncFailed },
            entitlementSource: { [] },
            autoLoad: false
        )

        let outcome = await manager.restorePurchases()
        XCTAssertEqual(outcome, .failed("Restore failed. Please try again."))
    }

    func testLegacyProductIdEntitlementUnlocksPremium() async {
        let manager = StoreManager(
            syncAppStore: {},
            entitlementSource: {
                [
                    EntitlementSnapshot(
                        productID: "com.foldz.app.premium.monthly",
                        productType: .autoRenewable,
                        revocationDate: nil
                    )
                ]
            },
            autoLoad: false
        )

        await manager.updateSubscriptionStatus()
        XCTAssertTrue(manager.isPremium)
    }

    func testNonConsumableLifetimeEntitlementUnlocksPremium() async {
        let manager = StoreManager(
            syncAppStore: {},
            entitlementSource: {
                [
                    EntitlementSnapshot(
                        productID: "com.foldz.lifetime",
                        productType: .nonConsumable,
                        revocationDate: nil
                    )
                ]
            },
            autoLoad: false
        )

        await manager.updateSubscriptionStatus()
        XCTAssertTrue(manager.isPremium)
    }

    func testRestoreReturnsRestoredForLifetimeEntitlement() async {
        let manager = StoreManager(
            syncAppStore: {},
            entitlementSource: {
                [
                    EntitlementSnapshot(
                        productID: "com.foldz.lifetime",
                        productType: .nonConsumable,
                        revocationDate: nil
                    )
                ]
            },
            autoLoad: false
        )

        let outcome = await manager.restorePurchases()
        XCTAssertEqual(outcome, .restored)
        XCTAssertTrue(manager.isPremium)
    }
}
