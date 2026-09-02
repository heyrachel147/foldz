import Foundation

enum AppSettings {
    /// Currency code selected by the user during onboarding (or changed in Settings).
    /// Set by WelcomeSheet when the user confirms their currency.
    /// Read by CurrencyFormat to render the correct symbol throughout the app.
    static let currencyCodeKey = "foldz_currency_code"
    static let userNameKey = "foldz_user_name"

    /// The active currency code: user-selected if set, otherwise device locale.
    static var currencyCode: String {
        UserDefaults.standard.string(forKey: currencyCodeKey)
            ?? Locale.autoupdatingCurrent.currency?.identifier
            ?? "USD"
    }

    static var userName: String {
        let stored = UserDefaults.standard.string(forKey: userNameKey) ?? ""
        return stored.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Whether the user has explicitly chosen a currency (vs relying on device locale).
    static var hasUserSelectedCurrency: Bool {
        UserDefaults.standard.object(forKey: currencyCodeKey) != nil
    }
}
