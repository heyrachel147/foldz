//
//  Typography.swift
//  Foldz
//
//  Brand typography tokens — single source of truth for the redesigned UI.
//  Replaces ad-hoc `.font(.system(size: X, weight: Y))` calls in views.
//
//  Brand-bible spec: Avenir, lowercase headlines, brand-verb copy.
//  SwiftUI note: iOS renders `.system` with `.default` design as SF Pro, which
//  is metrically compatible with Avenir Next. If you want literal Avenir,
//  load the font via `Font.custom("AvenirNext-Medium", size: 16)` — but the
//  weight ladder is more reliable through `.system()`.
//
//  v1.0 — 2026-07-30
//

import SwiftUI

enum Typography {

    // MARK: - Display (welcome screen, "stuffed!" celebration)

    /// 34pt heavy — the headline number on the envelope grid
    /// (e.g., "$4,040" ready-to-assign amount).
    static let heroNumber: Font = .system(size: 34, weight: .heavy, design: .default)

    /// 28pt bold — the welcome screen tagline ("give every dollar a job").
    static let welcomeHeadline: Font = .system(size: 28, weight: .bold, design: .default)

    /// 26pt bold — the "you're set" celebration headline.
    static let celebrationHeadline: Font = .system(size: 26, weight: .bold, design: .default)

    /// 24pt bold — the "stuffed!" moment headline.
    static let stuffedHeadline: Font = .system(size: 24, weight: .bold, design: .default)

    /// 22pt semibold — the "new envelope" form header.
    static let formHeader: Font = .system(size: 22, weight: .semibold, design: .default)

    // MARK: - Title (envelope rows, sheet titles)

    /// 20pt bold — the "first envelope" header in onboarding.
    static let titleBold: Font = .system(size: 20, weight: .bold, design: .default)

    /// 17pt bold — the toolbar title ("foldz", "new envelope").
    static let toolbarTitle: Font = .system(size: 17, weight: .bold, design: .default)

    /// 17pt heavy — the envelope remaining-amount text (e.g., "$61.20").
    static let envelopeAmount: Font = .system(size: 17, weight: .heavy, design: .default)

    // MARK: - Body

    /// 16pt semibold — envelope name ("groceries", "transport"), form labels.
    static let envelopeName: Font = .system(size: 16, weight: .semibold, design: .default)

    /// 16pt medium — primary body text, list row titles.
    static let body: Font = .system(size: 16, weight: .medium, design: .default)

    /// 15pt semibold — CTA button text ("stuff a new envelope", "get started").
    static let cta: Font = .system(size: 15, weight: .semibold, design: .default)

    /// 15pt medium — toolbar buttons ("cancel", "save").
    static let toolbarButton: Font = .system(size: 15, weight: .medium, design: .default)

    /// 14px medium — secondary body, button alternatives ("i already have an account").
    static let bodyMedium: Font = .system(size: 14, weight: .medium, design: .default)

    /// 13pt semibold — the "add income" link, period nav label.
    static let link: Font = .system(size: 13, weight: .semibold, design: .default)

    /// 13pt regular — onboarding subtitle ("know exactly what's spendable, always").
    static let subtitle: Font = .system(size: 13, weight: .regular, design: .default)

    // MARK: - Caption

    /// 13px semibold — envelope budgeted amount ("$200").
    static let budgetAmount: Font = .system(size: 13, weight: .semibold, design: .default)

    /// 11pt semibold — all caps headers ("ready to assign", "color", "icon").
    /// Used with `textCase(.uppercase)` modifier on the parent Text.
    static let label: Font = .system(size: 11, weight: .semibold, design: .default)

    /// 11pt regular — fine print, helper text, hint copy.
    static let caption: Font = .system(size: 11, weight: .regular, design: .default)

    // MARK: - Step number (onboarding "01 / 02 / 03")

    /// 13pt bold — the numbered step indicator in the "three steps" onboarding.
    static let stepNumber: Font = .system(size: 13, weight: .bold, design: .default)

    // MARK: - Convenience modifiers

    /// Lowercase text transform — applies to all brand-bible headlines.
    /// Use as `.textCase(.lowercase)` in Text or `.textCase(.lowercase)` on modifiers.
    static let lowercaseCase: Text.Case = .lowercase

    /// The "brand" weight ladder: 400, 500, 600, 700. Avoid anything below 400
    /// (too thin on iOS) or above 800 (looks heavy under Avenir).
    static let brandWeights: Font.Weight = .semibold
}
