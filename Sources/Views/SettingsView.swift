import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL
    @Environment(\.colorScheme) private var colorScheme

    @State private var showingPaywall = false
    @State private var showingExport = false
    @State private var paywallContext: PaywallView.Context = .generic

    // TODO: Replace with the live App Store ID before release.
    private let appStoreURL = URL(string: "https://apps.apple.com/app/id0000000000")!
    private let privacyURL = URL(string: "https://www.sparkbytdigital.com/apps/foldz/privacy/")!
    private let termsURL = URL(string: "https://www.sparkbytdigital.com/apps/foldz/terms/")!
    private let supportURL = URL(string: "https://www.sparkbytdigital.com/apps/foldz/support/")!

    var body: some View {
        NavigationStack {
            List {
                // Premium section
                if !storeManager.isPremium {
                    Section {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            paywallContext = .generic
                            showingPaywall = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.orange)
                                    .frame(width: 28)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Foldz Premium")
                                        .font(.body)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.primary)
                                    Text("Advanced periods · CSV export · Support development")
                                        .font(.caption)
                                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            }
                        }
                    }
                } else {
                    Section {
                        HStack(spacing: 12) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.green)
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Premium Active")
                                    .font(.body)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                Text("Thank you for supporting Foldz!")
                                    .font(.caption)
                                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            }
                        }
                    }
                }

                // Export section
                Section("Data") {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        if storeManager.isPremium {
                            showingExport = true
                        } else {
                            paywallContext = .export
                            showingPaywall = true
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 18))
                                .foregroundColor(.blue)
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Export CSV")
                                    .font(.body)
                                    .foregroundColor(.primary)
                                Text("Export transactions for the current period")
                                    .font(.caption)
                                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            }

                            Spacer()

                            if !storeManager.isPremium {
                                Image(systemName: "lock.fill")
                                    .font(.caption)
                                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            }
                        }
                    }
                }

                Section("Budget Period") {
                    ForEach(BudgetPeriod.allCases, id: \.self) { period in
                        let isLocked = !storeManager.isPremium && period != .monthly
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if isLocked {
                                paywallContext = .period
                                showingPaywall = true
                            } else {
                                budgetStore.setBudgetPeriod(period)
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: period.iconName)
                                    .font(.system(size: 18))
                                    .foregroundColor(isLocked ? .secondary : .green)
                                    .frame(width: 28)

                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(period.displayName)
                                            .font(.body)
                                            .foregroundColor(isLocked ? .secondary : .primary)

                                        if isLocked {
                                            Text("Premium")
                                                .font(.caption2)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Capsule().fill(Color.orange))
                                        }
                                    }

                                    Text(period.description)
                                        .font(.caption)
                                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                }

                                Spacer()

                                if isLocked {
                                    Image(systemName: "lock.fill")
                                        .font(.caption)
                                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                } else if budgetStore.budgetPeriod == period {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.green)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                    }
                }

                if storeManager.isPremium {
                    Section("Week Starts On") {
                        ForEach(WeekStart.allCases, id: \.self) { day in
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                budgetStore.setWeekStart(day)
                            } label: {
                                HStack {
                                    Text(day.displayName)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    if budgetStore.weekStart == day {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.green)
                                            .fontWeight(.semibold)
                                    }
                                }
                            }
                        }
                    }
                } else {
                    Section("Week Starts On") {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            paywallContext = .weekStart
                            showingPaywall = true
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text("Monday / Sunday")
                                            .font(.body)
                                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                                        Text("Premium")
                                            .font(.caption2)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Capsule().fill(Color.orange))
                                    }

                                    Text("Choose when your week starts")
                                        .font(.caption)
                                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                }

                                Spacer()

                                Image(systemName: "lock.fill")
                                    .font(.caption)
                                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            }
                        }
                    }
                }

                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("How periods work")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        Text("Your envelope spending resets at the start of each \(budgetStore.budgetPeriod.displayName.lowercased()) period. Income is tracked per period — use recurring income to auto-fill each period.")
                            .font(.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    }
                }

                Section("Legal") {
                    Button {
                        openURL(privacyURL)
                    } label: {
                        HStack {
                            Image(systemName: "lock.shield")
                                .foregroundColor(.green)
                                .frame(width: 28)
                            Text("Privacy Policy")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .font(.caption)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        }
                    }
                    .accessibilityHint("Opens the Foldz Privacy Policy in your browser.")

                    Button {
                        openURL(termsURL)
                    } label: {
                        HStack {
                            Image(systemName: "doc.text")
                                .foregroundColor(.blue)
                                .frame(width: 28)
                            Text("Terms of Use")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .font(.caption)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        }
                    }

                    Button {
                        openURL(supportURL)
                    } label: {
                        HStack {
                            Image(systemName: "questionmark.circle")
                                .foregroundColor(.orange)
                                .frame(width: 28)
                            Text("Support")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .font(.caption)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        }
                    }
                }

                Section("Support") {
                    Button {
                        openURL(appStoreURL)
                    } label: {
                        HStack {
                            Text("Rate Foldz")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .font(.caption)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        }
                    }
                    .accessibilityHint("Opens the App Store to rate Foldz.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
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
            .task {
                await storeManager.updateSubscriptionStatus()
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(BudgetStore())
        .environmentObject(StoreManager())
}
