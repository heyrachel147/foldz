//
//  BrandColors.swift
//  Foldz
//
//  Brand color tokens — single source of truth for the redesigned UI.
//  All UI colors flow from this file. No raw hex literals in views.
//
//  Spec source: strategy/02_brand_bible.md + Claude Design Envelope Grid Demo
//  v1.0 — 2026-07-30
//

import SwiftUI

// Non-failable hex initializer for compile-time-known brand tokens.
// Bypasses the failable `Color(hex:)` in Models/Envelope.swift so we can
// use these in `static let` declarations without force-unwrap noise.
extension Color {
    init(brandHex hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        _ = Scanner(string: hexSanitized).scanHexInt64(&rgb)
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

enum BrandColors {
    // MARK: - Primary palette

    /// Primary background — the cream that fills the entire app canvas.
    /// Use this as the base layer behind envelope cards, modals, and onboarding.
    static let cream       = Color(brandHex: "#F7F2E4")

    /// Page chrome — slightly darker than `cream`, used behind the iOS device
    /// frame in mocks. In production this is the visual break between the app
    /// content and any overlays (e.g., behind the welcome sheet).
    static let creamPage   = Color(brandHex: "#EDE8DA")

    // MARK: - Text

    /// Primary text — the deep sage used for headlines, body, and numbers.
    /// Replaces the system `.primary` in the redesigned views.
    static let sageDeep    = Color(brandHex: "#1F3D2E")

    /// Secondary text — headlines that sit at 50% opacity of sage.
    /// Replaces `.secondary` in the redesigned views.
    static let sageMid     = Color(brandHex: "#1F3D2E").opacity(0.55)

    /// Tertiary text — fine print, placeholders, hint copy.
    static let sageMuted   = Color(brandHex: "#1F3D2E").opacity(0.35)

    /// Quaternary text — disabled states, deactivated actions.
    static let sageFaint   = Color(brandHex: "#1F3D2E").opacity(0.20)

    // MARK: - Accents

    /// Brand-sage — primary action color (CTAs, "stuff a new envelope", toggle).
    /// Aligned with the brand bible's `#2F5D45`.
    static let sage        = Color(brandHex: "#2F5D45")

    /// Brand-sage accent — the lighter sage used for progress bars and soft fills.
    /// Aligned with the brand bible's `#4A8C6F`.
    static let sageAccent  = Color(brandHex: "#4A8C6F")

    /// Mascot face — the milky-cream that fills the coin's face, eyes, and shine.
    /// Same as `cream` but pulled out for semantic clarity in the mascot code.
    static let mascotFace  = Color(brandHex: "#F7F2E4")

    /// Mascot edge — the darker rim that gives the coin dimensionality.
    static let mascotEdge  = Color(brandHex: "#3E7A5E")

    /// Mascot center — the radial-gradient highlight on the coin's face.
    static let mascotCenter = Color(brandHex: "#7DC29B")

    // MARK: - Status

    /// Over-budget — terracotta. Used for `-$N.NN` and the over-budget progress bar.
    /// NOT red (red is the "AI-broke" tell). Terracotta matches the brand-bible
    /// "burnt sienna" palette.
    static let overBudget  = Color(brandHex: "#C2683A")

    /// Over-budget soft fill — the background tint of the over-budget progress bar.
    static let overBudgetSoft = Color(brandHex: "#C2683A").opacity(0.15)

    /// Safe — sageAccent at full opacity. Used as the "remaining > 60%" color
    /// for envelope remaining-amount text.
    static let safe        = sageAccent

    /// Caution — overBudget at full opacity. Used as the "remaining < 60%" color.
    static let caution     = overBudget

    /// Edge — same as caution, used for "remaining < 10%".
    static let edge        = overBudget

    /// Empty — same as caution, used for "remaining = 0".
    static let empty       = overBudget

    // MARK: - Surface

    /// Card background — same as `cream` for now. Reserved for future use if
    /// cards need a slightly different tint than the page background.
    static let card        = cream

    /// Divider hairline — 8% sage. Used for the row separators in the envelope list
    /// and the form dividers in the add-envelope sheet.
    static let divider     = Color(brandHex: "#2F5D45").opacity(0.08)

    /// Divider stronger — 18% sage. Used for the form underlines in the
    /// add-envelope sheet (name and amount fields).
    static let dividerStrong = Color(brandHex: "#2F5D45").opacity(0.18)

    /// Soft fill — 6% sage. Used for the small circle buttons in the header
    /// (settings cog, +) before they activate.
    static let softFill    = Color(brandHex: "#2F5D45").opacity(0.06)

    /// Onboarding dot — for the page indicator pills in the welcome flow.
    static let dotActive   = sage
    static let dotInactive = Color(brandHex: "#2F5D45").opacity(0.20)

    // MARK: - Category colors (5-color picker, replaces 12-color grid)

    /// The 5 brand-aligned category colors. Used in AddEnvelope color picker.
    /// Order matters — sage is the default (index 0).
    static let categoryColors: [String] = [
        "#4A8C6F", // sage (default)
        "#5C8A99", // slate
        "#C2683A", // terracotta
        "#8B5A5A", // dusty rose
        "#6B5B95"  // plum
    ]

    /// The 5 brand-aligned icon names. Used in AddEnvelope icon picker.
    /// SF Symbols — all supported on iOS 17+.
    static let categoryIcons: [String] = [
        "cart",          // groceries
        "car",           // transport
        "fork.knife",    // dining
        "gamecontroller", // fun
        "house"          // home
    ]
}
