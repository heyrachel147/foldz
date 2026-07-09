import XCTest
@testable import Foldz

@MainActor
final class StorePremiumStateTests: XCTestCase {
    func testDisplayBillingPeriodMapping() {
        let manager = StoreManager(autoLoad: false)

        XCTAssertEqual(manager.displayBillingPeriod(for: SubscriptionProduct.monthly.rawValue), "month")
        XCTAssertEqual(manager.displayBillingPeriod(for: SubscriptionProduct.yearly.rawValue), "year")
        XCTAssertNil(manager.displayBillingPeriod(for: SubscriptionProduct.lifetime.rawValue))
        XCTAssertNil(manager.displayBillingPeriod(for: "unknown.product"))
    }

    func testKnownSubscriptionProductIncludesLegacyIds() {
        let manager = StoreManager(autoLoad: false)

        XCTAssertTrue(manager.isKnownSubscriptionProduct(id: "com.foldz.monthly"))
        XCTAssertTrue(manager.isKnownSubscriptionProduct(id: "com.foldz.lifetime"))
        XCTAssertTrue(manager.isKnownSubscriptionProduct(id: "com.foldz.app.premium.monthly"))
        XCTAssertFalse(manager.isKnownSubscriptionProduct(id: "com.example.unknown"))
    }
}
