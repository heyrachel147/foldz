//
//  Typography.swift
//  Foldz
//
//  Brand typography tokens — single source of truth for the redesigned UI.
//  Uses Merriweather (serif) for headlines and Inter (sans-serif) for body.
//  Fonts registered in Info.plist under UIAppFonts.
//
//  v2.0 — 2026-08-31 — Merriweather + Inter, matching contact-sheet spec
//

import SwiftUI

// MARK: - Font Helpers

/// Loads a bundled font by exact name. Prefer Typography constants over this directly.
func brandFont(_ name: String, size: CGFloat) -> Font {
    Font.custom(name, size: size)
}

// MARK: - Brand Font Names

enum BrandFonts {
    // Serif — headlines, emphasis
    static let merriweatherRegular = "Merriweather-Regular"
    static let merriweatherSemiBold = "Merriweather-SemiBold"

    // Sans-serif — body, UI
    static let interRegular = "Inter-Regular"
    static let interMedium = "Inter-Medium"
    static let interSemiBold = "Inter-SemiBold"
}

// MARK: - Typography

enum Typography {

    // MARK: - Display (hero moments)

    /// 34pt Merriweather Bold — "$4,040" ready-to-assign hero number.
    static let heroNumber: Font = brandFont(BrandFonts.merriweatherSemiBold, size: 34)

    /// 36pt Merriweather SemiBold — onboarding headline.
    static let welcomeHeadline: Font = brandFont(BrandFonts.merriweatherSemiBold, size: 36)

    /// 26pt Merriweather Bold — "you're all set!" celebration headline.
    static let celebrationHeadline: Font = brandFont(BrandFonts.merriweatherSemiBold, size: 26)

    /// 24pt Merriweather Bold — "stuffed!" moment headline.
    static let stuffedHeadline: Font = brandFont(BrandFonts.merriweatherSemiBold, size: 24)

    /// 22pt Merriweather SemiBold — "new envelope" form header, screen titles.
    static let formHeader: Font = brandFont(BrandFonts.merriweatherSemiBold, size: 22)

    // MARK: - Title

    /// 20pt Merriweather Bold — "Your envelopes", "Activity", "Insights" screen titles.
    static let title: Font = brandFont(BrandFonts.merriweatherSemiBold, size: 20)

    /// 17pt Inter SemiBold — envelope remaining-amount (e.g., "$61.20").
    static let envelopeAmount: Font = brandFont(BrandFonts.interSemiBold, size: 17)

    // MARK: - Body

    /// 16pt Inter SemiBold — envelope name ("groceries", "transport").
    static let envelopeName: Font = brandFont(BrandFonts.interSemiBold, size: 16)

    /// 16pt Inter Medium — primary body text, list row titles.
    static let body: Font = brandFont(BrandFonts.interMedium, size: 16)

    /// 15pt Inter SemiBold — CTA button text ("stuff a new envelope", "get started").
    static let cta: Font = brandFont(BrandFonts.interSemiBold, size: 15)

    /// 15pt Inter Medium — toolbar buttons ("cancel", "save").
    static let toolbarButton: Font = brandFont(BrandFonts.interMedium, size: 15)

    /// 14pt Inter Medium — secondary body, button alternatives.
    static let bodyMedium: Font = brandFont(BrandFonts.interMedium, size: 14)

    /// 13pt Inter SemiBold — "add income" link, period nav label.
    static let link: Font = brandFont(BrandFonts.interSemiBold, size: 13)

    /// 15pt Inter Regular — onboarding subtitle, helper text.
    static let subtitle: Font = brandFont(BrandFonts.interRegular, size: 15)

    // MARK: - Caption

    /// 13pt Inter SemiBold — envelope budgeted amount ("$200").
    static let budgetAmount: Font = brandFont(BrandFonts.interSemiBold, size: 13)

    /// 11pt Inter SemiBold — all-caps labels ("READY TO ASSIGN", "COLOR", "ICON").
    static let label: Font = brandFont(BrandFonts.interSemiBold, size: 11)

    /// 11pt Inter Regular — fine print, helper text, hint copy.
    static let caption: Font = brandFont(BrandFonts.interRegular, size: 11)

    // MARK: - Step number (onboarding)

    /// 13pt Inter Bold — the numbered step indicator in onboarding.
    static let stepNumber: Font = brandFont(BrandFonts.interSemiBold, size: 13)

    // MARK: - Convenience modifiers

    /// Lowercase text transform — applies to brand-bible headlines.
    static let lowercaseCase: Text.Case = .lowercase

    /// Uppercase text transform — applies to label-style headings.
    static let uppercaseCase: Text.Case = .uppercase
}
