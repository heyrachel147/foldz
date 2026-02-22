import SwiftUI

// MARK: - Currency Formatting

enum CurrencyFormat {
    /// Format a Decimal as USD currency.
    /// - Parameters:
    ///   - amount: The amount to format
    ///   - compact: If true, drops cents on whole numbers (e.g. "$200" instead of "$200.00")
    /// - Returns: Formatted currency string (e.g. "$142.50" or "$200")
    static func format(_ amount: Decimal, compact: Bool = false) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.currencySymbol = "$"
        if compact {
            let rounded = NSDecimalNumber(decimal: amount).doubleValue
            if rounded == rounded.rounded(.towardZero) && rounded.truncatingRemainder(dividingBy: 1) == 0 {
                formatter.maximumFractionDigits = 0
            }
        }
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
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
