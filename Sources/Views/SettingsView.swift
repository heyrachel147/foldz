//
//  SettingsView.swift
//  Foldz
//
//  Redesigned settings matching contact-sheet spec:
//  - Mascot avatar + member info header
//  - Settings rows (Personal info, Notifications, Rhythm, Currency, Help, Privacy)
//  - Sign out in red
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL
    @Environment(\.colorScheme) private var colorScheme
    var showsDoneButton: Bool = true

    @State private var showingPaywall = false
    @State private var showingExport = false
    @State private var showingSignOutConfirm = false
    @State private var showingPersonalInfo = false
    @State private var showingNotifications = false
    @State private var showingRhythm = false
    @State private var showingCurrency = false
    @State private var paywallContext: PaywallView.Context = .generic
    @AppStorage(AppSettings.userNameKey) private var userName: String = ""
    @AppStorage(AppSettings.currencyCodeKey) private var currencyCode: String = AppSettings.currencyCode

    // TODO: Replace with live URLs before release
    private let appStoreURL = URL(string: "https://apps.apple.com/app/id0000000000")!
    private let privacyURL = URL(string: "https://www.sparkbytdigital.com/apps/foldz/privacy/")!
    private let termsURL = URL(string: "https://www.sparkbytdigital.com/apps/foldz/terms/")!
    private let supportURL = URL(string: "https://www.sparkbytdigital.com/apps/foldz/support/")!

    var body: some View {
        NavigationStack {
            List {
                // Profile header
                profileHeader
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 8, trailing: 16))

                // Settings sections
                settingsSections
                    .listRowBackground(BrandColors.card(for: colorScheme))

                // Sign out
                signOutSection
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 24, trailing: 16))
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(BrandColors.background(for: colorScheme))
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if showsDoneButton {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") {
                            dismiss()
                        }
                        .font(Typography.toolbarButton)
                        .foregroundColor(BrandColors.sage)
                    }
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView(context: paywallContext)
                    .environmentObject(storeManager)
            }
            .sheet(isPresented: $showingExport) {
                ExportView()
                    .environmentObject(budgetStore)
            }
            .sheet(isPresented: $showingPersonalInfo) {
                PersonalInfoSheet(userName: $userName)
            }
            .sheet(isPresented: $showingNotifications) {
                NotificationsSettingsSheet()
            }
            .sheet(isPresented: $showingRhythm) {
                RhythmSettingsSheet()
                    .environmentObject(budgetStore)
                    .environmentObject(storeManager)
            }
            .sheet(isPresented: $showingCurrency) {
                CurrencySettingsSheet(selectedCurrencyCode: $currencyCode)
            }
            .alert("Sign Out?", isPresented: $showingSignOutConfirm) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    // TODO: implement sign out
                }
            } message: {
                Text("Your data will remain on this device.")
            }
            .task {
                await storeManager.updateSubscriptionStatus()
            }
        }
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        HStack(spacing: 16) {
            FoldzMascotAnimation(asset: .ready, width: 76, play: false)
                .frame(width: 76, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(displayName)
                    .font(Typography.formHeader)
                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                Text("Member since Jan 2024")
                    .font(Typography.subtitle)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                if storeManager.isPremium {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.orange)
                        Text("Premium")
                            .font(Typography.caption)
                            .foregroundColor(.orange)
                    }
                }
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(BrandColors.card(for: colorScheme))
        )
    }

    // MARK: - Settings Sections

    private var settingsSections: some View {
        Group {
            // Personal Info
            Section {
                SettingsRow(
                    icon: "person.fill",
                    iconColor: BrandColors.sage,
                    title: "Personal info",
                    colorScheme: colorScheme
                ) {
                    showingPersonalInfo = true
                }
            }

            // Notifications
            Section {
                SettingsRow(
                    icon: "bell.fill",
                    iconColor: BrandColors.sage,
                    title: "Notifications",
                    colorScheme: colorScheme
                ) {
                    showingNotifications = true
                }
            }

            // Rhythm (budget period)
            Section {
                SettingsRow(
                    icon: "calendar",
                    iconColor: BrandColors.sage,
                    title: "Rhythm",
                    trailing: budgetStore.budgetPeriod.displayName,
                    colorScheme: colorScheme
                ) {
                    showingRhythm = true
                }

                SettingsRow(
                    icon: "dollarsign.circle.fill",
                    iconColor: BrandColors.sage,
                    title: "Currency",
                    trailing: currencyCode,
                    colorScheme: colorScheme
                ) {
                    showingCurrency = true
                }
            }

            // Premium features (if not premium)
            if !storeManager.isPremium {
                Section {
                    Button {
                        paywallContext = .generic
                        showingPaywall = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.orange)
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Upgrade to Premium")
                                    .font(Typography.envelopeName)
                                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                                Text("Advanced periods · CSV export · Support development")
                                    .font(Typography.caption)
                                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        }
                    }
                }
            }

            // Help & FAQ
            Section {
                SettingsRow(
                    icon: "questionmark.circle.fill",
                    iconColor: BrandColors.sage,
                    title: "Help & FAQ",
                    colorScheme: colorScheme,
                    showChevron: false
                ) {
                    openURL(supportURL)
                }

                SettingsRow(
                    icon: "lock.shield.fill",
                    iconColor: BrandColors.sage,
                    title: "Privacy",
                    colorScheme: colorScheme,
                    showChevron: false
                ) {
                    openURL(privacyURL)
                }
            }

            // Version
            Section {
                HStack {
                    Text("Version")
                        .font(Typography.body)
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                    Spacer()
                    Text("1.1.0")
                        .font(Typography.subtitle)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
            }
        }
    }

    // MARK: - Sign Out

    private var signOutSection: some View {
        Button {
            showingSignOutConfirm = true
        } label: {
            HStack {
                Spacer()
                Text("Sign out")
                    .font(Typography.cta)
                    .foregroundColor(BrandColors.overBudget)
                Spacer()
            }
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(BrandColors.overBudget.opacity(0.3), lineWidth: 1)
            )
        }
    }

    private var displayName: String {
        let trimmed = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Your profile" : trimmed
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    var trailing: String? = nil
    let colorScheme: ColorScheme
    var showChevron: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(iconColor)
                    .frame(width: 28)

                Text(title)
                    .font(Typography.envelopeName)
                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                Spacer()

                if let trailing = trailing {
                    Text(trailing)
                        .font(Typography.subtitle)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }

                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(BrandColors.mutedText(for: colorScheme))
                }
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView()
        .environmentObject(BudgetStore())
        .environmentObject(StoreManager())
}

private struct PersonalInfoSheet: View {
    @Binding var userName: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var draftName: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Your name", text: $draftName)
                        .textInputAutocapitalization(.words)
                }
            }
            .navigationTitle("Personal info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        userName = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
                        dismiss()
                    }
                    .font(Typography.toolbarButton)
                    .foregroundColor(BrandColors.sage)
                }
            }
            .onAppear {
                draftName = userName
            }
        }
    }
}

private struct NotificationsSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("foldz_notifications_enabled") private var notificationsEnabled = false
    @AppStorage("foldz_budget_reminders_enabled") private var budgetRemindersEnabled = true

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Notifications", isOn: $notificationsEnabled)
                    Toggle("Budget reminders", isOn: $budgetRemindersEnabled)
                        .disabled(!notificationsEnabled)
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(Typography.toolbarButton)
                        .foregroundColor(BrandColors.sage)
                }
            }
            .background(BrandColors.background(for: colorScheme))
        }
    }
}

private struct RhythmSettingsSheet: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(BudgetPeriod.allCases, id: \.self) { period in
                        let isLocked = !storeManager.isPremium && period != .monthly
                        Button {
                            if isLocked {
                                showingPaywall = true
                            } else {
                                budgetStore.setBudgetPeriod(period)
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: period.iconName)
                                    .foregroundColor(isLocked ? BrandColors.mutedText(for: colorScheme) : BrandColors.sage)
                                    .frame(width: 26)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(period.displayName)
                                        .font(Typography.envelopeName)
                                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                                    Text(period.description)
                                        .font(Typography.caption)
                                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                }

                                Spacer()

                                if isLocked {
                                    Image(systemName: "lock.fill")
                                        .font(.caption)
                                        .foregroundColor(BrandColors.mutedText(for: colorScheme))
                                } else if budgetStore.budgetPeriod == period {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(BrandColors.sage)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Rhythm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(Typography.toolbarButton)
                        .foregroundColor(BrandColors.sage)
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView(context: .period)
                    .environmentObject(storeManager)
            }
        }
    }
}

private struct CurrencySettingsSheet: View {
    @Binding var selectedCurrencyCode: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private let currencies: [(code: String, name: String, symbol: String)] = [
        ("USD", "US Dollar", "$"),
        ("SGD", "Singapore Dollar", "S$"),
        ("AUD", "Australian Dollar", "A$"),
        ("EUR", "Euro", "EUR"),
        ("GBP", "British Pound", "GBP"),
        ("CAD", "Canadian Dollar", "C$"),
        ("JPY", "Japanese Yen", "JPY"),
        ("INR", "Indian Rupee", "INR")
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(currencies, id: \.code) { currency in
                    Button {
                        selectedCurrencyCode = currency.code
                    } label: {
                        HStack {
                            Text(currency.symbol)
                                .font(Typography.body)
                                .foregroundColor(BrandColors.sage)
                                .frame(width: 42, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(currency.code)
                                    .font(Typography.envelopeName)
                                    .foregroundColor(BrandColors.primaryText(for: colorScheme))
                                Text(currency.name)
                                    .font(Typography.caption)
                                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            }
                            Spacer()
                            if selectedCurrencyCode == currency.code {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(BrandColors.sage)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("Currency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(Typography.toolbarButton)
                        .foregroundColor(BrandColors.sage)
                }
            }
        }
    }
}
