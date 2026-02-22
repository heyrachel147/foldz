import Foundation
import SwiftUI

struct Envelope: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var budgetedAmount: Decimal
    var colorHex: String
    var iconName: String
    var rolloverEnabled: Bool
    var isArchived: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        budgetedAmount: Decimal = 0,
        colorHex: String = "#4A8C6F",
        iconName: String = "folder",
        rolloverEnabled: Bool = true,
        isArchived: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.budgetedAmount = budgetedAmount
        self.colorHex = colorHex
        self.iconName = iconName
        self.rolloverEnabled = rolloverEnabled
        self.isArchived = isArchived
        self.createdAt = createdAt
    }

    var color: Color {
        Color(hex: colorHex) ?? .green
    }
}

extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }

        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b)
    }
}
