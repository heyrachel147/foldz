import Foundation
import SwiftUI

enum BudgetPeriod: String, CaseIterable, Codable {
    case weekly = "weekly"
    case biweekly = "biweekly"
    case monthly = "monthly"

    var displayName: String {
        switch self {
        case .weekly: return "Weekly"
        case .biweekly: return "Every 2 weeks"
        case .monthly: return "Monthly"
        }
    }

    var description: String {
        switch self {
        case .weekly: return "Envelopes reset every week"
        case .biweekly: return "Envelopes reset every two weeks"
        case .monthly: return "Envelopes reset every month"
        }
    }

    var iconName: String {
        switch self {
        case .weekly: return "calendar.badge.clock"
        case .biweekly: return "calendar"
        case .monthly: return "calendar.circle"
        }
    }
}

enum WeekStart: Int, CaseIterable, Codable {
    case sunday = 1
    case monday = 2

    var displayName: String {
        switch self {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        }
    }
}

struct BudgetPeriodInfo: Equatable {
    let startDate: Date
    let endDate: Date
    let displayName: String

    // MARK: - Factory Methods

    static func current(period: BudgetPeriod, anchorDate: Date? = nil, weekStart: WeekStart = .monday) -> BudgetPeriodInfo {
        return forDate(Date(), period: period, anchorDate: anchorDate, weekStart: weekStart)
    }

    static func forDate(_ date: Date, period: BudgetPeriod, anchorDate: Date? = nil, weekStart: WeekStart = .monday) -> BudgetPeriodInfo {
        var calendar = Calendar.current
        calendar.firstWeekday = weekStart.rawValue

        switch period {
        case .weekly:
            let interval = calendar.dateInterval(of: .weekOfYear, for: date)!
            let weekStartDate = interval.start
            let weekEndDate = calendar.date(byAdding: .day, value: 6, to: weekStartDate)!
            return BudgetPeriodInfo(
                startDate: weekStartDate,
                endDate: weekEndDate,
                displayName: formatDateRange(start: weekStartDate, end: weekEndDate)
            )

        case .biweekly:
            let anchor = anchorDate ?? calendar.date(byAdding: .month, value: -1, to: date)!
            let daysSinceAnchor = calendar.dateComponents([.day], from: anchor, to: date).day ?? 0
            let periodIndex = daysSinceAnchor / 14
            let periodStart = calendar.date(byAdding: .day, value: periodIndex * 14, to: anchor)!
            let periodEnd = calendar.date(byAdding: .day, value: 13, to: periodStart)!
            return BudgetPeriodInfo(
                startDate: periodStart,
                endDate: periodEnd,
                displayName: formatDateRange(start: periodStart, end: periodEnd)
            )

        case .monthly:
            let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: monthStart)!
            let monthEnd = calendar.date(byAdding: .day, value: -1, to: nextMonth)!
            return BudgetPeriodInfo(
                startDate: monthStart,
                endDate: monthEnd,
                displayName: monthStart.formatted(.dateTime.month(.wide).year())
            )
        }
    }

    // MARK: - Navigation

    func previous(period: BudgetPeriod, anchorDate: Date? = nil, weekStart: WeekStart = .monday) -> BudgetPeriodInfo {
        let calendar = Calendar.current
        let newRef: Date
        switch period {
        case .weekly:
            newRef = calendar.date(byAdding: .weekOfYear, value: -1, to: startDate)!
        case .biweekly:
            newRef = calendar.date(byAdding: .day, value: -14, to: startDate)!
        case .monthly:
            newRef = calendar.date(byAdding: .month, value: -1, to: startDate)!
        }
        return BudgetPeriodInfo.forDate(newRef, period: period, anchorDate: anchorDate, weekStart: weekStart)
    }

    func next(period: BudgetPeriod, anchorDate: Date? = nil, weekStart: WeekStart = .monday) -> BudgetPeriodInfo {
        let calendar = Calendar.current
        let newRef: Date
        switch period {
        case .weekly:
            newRef = calendar.date(byAdding: .weekOfYear, value: 1, to: startDate)!
        case .biweekly:
            newRef = calendar.date(byAdding: .day, value: 14, to: startDate)!
        case .monthly:
            newRef = calendar.date(byAdding: .month, value: 1, to: startDate)!
        }
        return BudgetPeriodInfo.forDate(newRef, period: period, anchorDate: anchorDate, weekStart: weekStart)
    }

    // MARK: - Helpers

    private static func formatDateRange(start: Date, end: Date) -> String {
        let formatter = DateFormatter()
        let calendar = Calendar.current

        // If same month, use "Feb 3 – 9" format
        if calendar.component(.month, from: start) == calendar.component(.month, from: end) {
            formatter.dateFormat = "MMM d"
            let startStr = formatter.string(from: start)
            formatter.dateFormat = "d"
            let endStr = formatter.string(from: end)
            return "\(startStr) – \(endStr)"
        } else {
            // Cross-month: "Jan 27 – Feb 9"
            formatter.dateFormat = "MMM d"
            return "\(formatter.string(from: start)) – \(formatter.string(from: end))"
        }
    }
}
