import XCTest
@testable import Foldz

final class BudgetPeriodInfoTests: XCTestCase {
    func testWeeklyPeriodStartsOnMonday() {
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(from: DateComponents(year: 2026, month: 3, day: 4))!

        let period = BudgetPeriodInfo.forDate(date, period: .weekly, weekStart: .monday)

        XCTAssertEqual(calendar.component(.weekday, from: period.startDate), WeekStart.monday.rawValue)
        XCTAssertEqual(calendar.dateComponents([.day], from: period.startDate, to: period.endDate).day, 6)
    }

    func testBiweeklyPeriodHas14Days() {
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(from: DateComponents(year: 2026, month: 3, day: 8))!
        let anchor = calendar.date(from: DateComponents(year: 2026, month: 2, day: 22))!

        let period = BudgetPeriodInfo.forDate(date, period: .biweekly, anchorDate: anchor, weekStart: .monday)

        XCTAssertEqual(calendar.dateComponents([.day], from: period.startDate, to: period.endDate).day, 13)
    }

    func testMonthlyPeriodEndsInSameMonth() {
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(from: DateComponents(year: 2026, month: 2, day: 15))!

        let period = BudgetPeriodInfo.forDate(date, period: .monthly)

        XCTAssertEqual(calendar.component(.month, from: period.startDate), 2)
        XCTAssertEqual(calendar.component(.month, from: period.endDate), 2)
    }
}
