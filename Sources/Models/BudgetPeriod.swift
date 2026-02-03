import Foundation
import SwiftUI

enum BudgetPeriod: String, CaseIterable, Codable {
    case weekly = "weekly"
    case biweekly = "biweekly"
    case monthly = "monthly"

    var displayName: String {
        switch self {
        case .weekly: return "Weekly"
        case .biweekly: return "Bi-weekly"
        case .monthly: return "Monthly"
        }
    }
}

struct BudgetPeriodInfo {
    let startDate: Date
    let endDate: Date
    let displayName: String

    static func current(period: BudgetPeriod, anchorDate: Date? = nil) -> BudgetPeriodInfo {
        let calendar = Calendar.current
        let now = Date()

        switch period {
        case .weekly:
            let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
            return BudgetPeriodInfo(
                startDate: weekStart,
                endDate: calendar.date(byAdding: .day, value: 6, to: weekStart)!,
                displayName: "Week of \(weekStart.formatted(date: .abbreviated, time: .omitted))"
            )

        case .biweekly:
            let anchor = anchorDate ?? calendar.date(byAdding: .month, value: -1, from: now)!
            let weeksSinceAnchor = calendar.dateComponents([.weekOfYear], from: anchor, to: now).weekOfYear ?? 0
            let periodNumber = (weeksSinceAnchor / 2) % 26
            let periodStart = calendar.date(byAdding: .weekOfYear, value: periodNumber * 2, to: anchor)!
            return BudgetPeriodInfo(
                startDate: periodStart,
                endDate: calendar.date(byAdding: .day, value: 13, to: periodStart)!,
                displayName: "Period \(periodNumber + 1)"
            )

        case .monthly:
            let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            let monthEnd = calendar.date(byAdding: .month, value: 1, to: monthStart)!
            return BudgetPeriodInfo(
                startDate: monthStart,
                endDate: calendar.date(byAdding: .day, value: -1, to: monthEnd)!,
                displayName: monthStart.formatted(date: .abbreviated, time: .omitted)
            )
        }
    }
}
