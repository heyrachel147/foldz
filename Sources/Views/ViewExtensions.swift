import SwiftUI

// MARK: - Currency Formatting

enum CurrencyFormat {
    private static var formatterCache: [String: NumberFormatter] = [:]
    private static let formatterLock = NSLock()

    /// Format a Decimal as locale currency.
    /// - Parameters:
    ///   - amount: The amount to format
    ///   - compact: If true, drops cents on whole numbers (e.g. "$200" instead of "$200.00")
    /// - Returns: Formatted currency string (e.g. "$142.50" or "$200")
    static func format(_ amount: Decimal, compact: Bool = false) -> String {
        let rounded = NSDecimalNumber(decimal: amount).doubleValue
        let isWhole = rounded == rounded.rounded(.towardZero) && rounded.truncatingRemainder(dividingBy: 1) == 0
        let hideFractionDigits = compact && isWhole
        let formatter = formatter(hideFractionDigits: hideFractionDigits)

        if let result = formatter.string(from: amount as NSDecimalNumber) {
            return result
        }
        return "0.00"
    }

    private static func formatter(hideFractionDigits: Bool) -> NumberFormatter {
        let locale = Locale.autoupdatingCurrent
        let overrideCode = AppSettings.currencyCodeOverride
        let key = "\(locale.identifier)|\(overrideCode ?? "none")|\(hideFractionDigits)"

        formatterLock.lock()
        defer { formatterLock.unlock() }

        if let cached = formatterCache[key] {
            return cached
        }

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        if let overrideCode {
            formatter.currencyCode = overrideCode
        }
        if hideFractionDigits {
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 0
        }
        formatterCache[key] = formatter
        return formatter
    }
}

// MARK: - Corner Radius Extension

// Extension to apply corner radius to specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
