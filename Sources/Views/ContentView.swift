import SwiftUI

struct ContentView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var onboardingManager: OnboardingManager
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var reviewManager = ReviewRequestManager()
    @State private var selectedTab: FoldzMainTab = .home
    @State private var showingAddIncome = false
    @State private var showingAddEnvelope = false
    @State private var showingIncomeList = false
    @State private var showingMoveMoney = false

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeDashboardView(
                    selectedTab: $selectedTab,
                    showingAddEnvelope: $showingAddEnvelope
                )
                .navigationDestination(for: Envelope.self) { envelope in
                    EnvelopeDetailView(envelope: envelope)
                }
                .navigationTitle("Foldz")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    addMenuToolbar
                }
            }
            .tabItem { Label("Home", systemImage: "house") }
            .tag(FoldzMainTab.home)

            NavigationStack {
                EnvelopeListView(showingAddEnvelope: $showingAddEnvelope)
                    .navigationTitle("Your envelopes")
                    .navigationBarTitleDisplayMode(.large)
                    .toolbar {
                        addMenuToolbar
                    }
            }
            .tabItem { Label("Envelopes", systemImage: "envelope") }
            .tag(FoldzMainTab.envelopes)

            NavigationStack {
                AddActionsView(
                    showingAddEnvelope: $showingAddEnvelope,
                    showingAddIncome: $showingAddIncome,
                    showingMoveMoney: $showingMoveMoney
                )
            }
            .tabItem { Label("Add", systemImage: "plus.circle.fill") }
            .tag(FoldzMainTab.add)

            NavigationStack {
                ActivityView()
            }
            .tabItem { Label("Activity", systemImage: "chart.bar") }
            .tag(FoldzMainTab.activity)

            SettingsView(showsDoneButton: false)
                .environmentObject(budgetStore)
                .environmentObject(storeManager)
            .tabItem { Label("Profile", systemImage: "person") }
            .tag(FoldzMainTab.profile)
        }
        .tint(BrandColors.sage)
        .sheet(isPresented: $showingAddIncome) {
            AddIncomeView {
                selectedTab = .home
            }
                .environmentObject(budgetStore)
        }
        .sheet(isPresented: $showingIncomeList) {
            IncomeListView()
                .environmentObject(budgetStore)
        }
        .sheet(isPresented: $showingAddEnvelope) {
            AddEnvelopeView()
                .environmentObject(budgetStore)
        }
        .sheet(isPresented: $showingMoveMoney) {
            MoveMoneyView()
                .environmentObject(budgetStore)
        }
        .fullScreenCover(isPresented: Binding(
            get: { onboardingManager.shouldShowWelcome },
            set: { _ in }
        )) {
            WelcomeSheet(onDismiss: {
                onboardingManager.dismissWelcome()
                if budgetStore.envelopes.contains(where: { !$0.isArchived }) {
                    selectedTab = .envelopes
                }
            })
            .environmentObject(budgetStore)
            .environmentObject(storeManager)
        }
        #if DEBUG
        .sheet(isPresented: $onboardingManager.debugShowPaywall) {
            PaywallView()
                .environmentObject(storeManager)
        }
        .sheet(isPresented: $onboardingManager.debugShowSpendSheet) {
            if let first = budgetStore.envelopes.first {
                SpendSheet(envelope: first)
                    .environmentObject(budgetStore)
                    .environmentObject(onboardingManager)
                    .environmentObject(storeManager)
            }
        }
        .onAppear {
            let args = ProcessInfo.processInfo.arguments
            if args.contains("-showPaywall") || args.contains("-showSpendSheet") {
                onboardingManager.debugShowPaywall = false
                onboardingManager.debugShowSpendSheet = false
            }
            // Screenshot helper: skip welcome, jump straight to EnvelopeSetupView
            if args.contains("-screenshotMode") {
                onboardingManager.welcomeSeen = true
            }
        }
        #endif
        .fullScreenCover(isPresented: Binding(
            get: { ProcessInfo.processInfo.arguments.contains("-screenshotMode") },
            set: { _ in }
        )) {
            EnvelopeSetupView()
                .environmentObject(budgetStore)
                .environmentObject(storeManager)
        }
    }

    @ToolbarContentBuilder
    private var addMenuToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button { showingAddEnvelope = true } label: {
                    Label("Add Envelope", systemImage: "folder.badge.plus")
                }
                Button { showingAddIncome = true } label: {
                    Label("Add Income", systemImage: "plus.circle")
                }
                Button { showingMoveMoney = true } label: {
                    Label("Move Money", systemImage: "arrow.left.arrow.right")
                }
                Divider()
                Button {
                    if !onboardingManager.viewIncomeHintDismissed {
                        onboardingManager.dismissViewIncomeHint()
                    }
                    showingIncomeList = true
                } label: {
                    Label("View Income", systemImage: "list.bullet")
                }
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundColor(BrandColors.sage)
            }
        }
    }
}

private enum FoldzMainTab: Hashable {
    case home, envelopes, add, activity, profile
}

private struct AddActionsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var showingAddEnvelope: Bool
    @Binding var showingAddIncome: Bool
    @Binding var showingMoveMoney: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Add")
                .font(Typography.title)
                .foregroundColor(BrandColors.primaryText(for: colorScheme))
                .padding(.top, 12)

            AddActionButton(
                title: "Add income",
                subtitle: "Put new money into Ready to Assign.",
                icon: "plus.circle.fill",
                colorScheme: colorScheme
            ) {
                showingAddIncome = true
            }

            AddActionButton(
                title: "Create envelope",
                subtitle: "Give part of your money a purpose.",
                icon: "envelope.fill",
                colorScheme: colorScheme
            ) {
                showingAddEnvelope = true
            }

            AddActionButton(
                title: "Move money",
                subtitle: "Shift money between envelopes.",
                icon: "arrow.left.arrow.right",
                colorScheme: colorScheme
            ) {
                showingMoveMoney = true
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .background(BrandColors.background(for: colorScheme))
        .navigationTitle("Add")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AddActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let colorScheme: ColorScheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(BrandColors.softFill(for: colorScheme))
                        .frame(width: 42, height: 42)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(BrandColors.sage)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(Typography.envelopeName)
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                    Text(subtitle)
                        .font(Typography.subtitle)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(BrandColors.mutedText(for: colorScheme))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(BrandColors.card(for: colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(BrandColors.dividerColor(for: colorScheme), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

private struct HomeDashboardView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var onboardingManager: OnboardingManager
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage(AppSettings.userNameKey) private var userName: String = ""

    @Binding var selectedTab: FoldzMainTab
    @Binding var showingAddEnvelope: Bool
    @State private var showingInsights = false

    private var activeEnvelopes: [Envelope] {
        budgetStore.envelopes.filter { !$0.isArchived }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(Typography.envelopeName)
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                    Text("Here's what's left to spend.")
                        .font(Typography.subtitle)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                .padding(.top, 8)

                totalLeftCard

                if onboardingManager.shouldShowViewIncomeHint && !budgetStore.incomeRecords.isEmpty && !onboardingManager.shouldShowFirstSpendDemo(
                    hasEnvelopes: !activeEnvelopes.isEmpty,
                    hasTransactions: !budgetStore.transactions.isEmpty
                ) {
                    OnboardingHintCard(
                        icon: "dollarsign.circle.fill",
                        text: "Use + menu to view and edit your income",
                        tintColor: BrandColors.sage,
                        onDismiss: { onboardingManager.dismissViewIncomeHint() }
                    )
                }

                if activeEnvelopes.isEmpty {
                    EmptyEnvelopesView {
                        onboardingManager.welcomeSeen = true
                        showingAddEnvelope = true
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }
                } else {
                    envelopeSummary
                    spendingNudge
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(BrandColors.background(for: colorScheme))
        .navigationDestination(isPresented: $showingInsights) {
            InsightsView()
        }
    }

    private var totalLeftCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Total left to spend")
                .font(Typography.caption)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))

            Text(CurrencyFormat.format(totalLeftToSpend))
                .font(Typography.heroNumber)
                .foregroundColor(BrandColors.sage)
                .contentTransition(.numericText())

            HStack {
                Text("across \(activeEnvelopes.count) envelope\(activeEnvelopes.count == 1 ? "" : "s")")
                    .font(Typography.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                Spacer()

                Button {
                    showingInsights = true
                } label: {
                    HStack(spacing: 4) {
                        Text("View summary")
                        Image(systemName: "arrow.right")
                    }
                    .font(Typography.link)
                    .foregroundColor(BrandColors.sage)
                }
                .buttonStyle(.plain)
            }

            if budgetStore.readyToAssign != 0 {
                Divider()
                    .background(BrandColors.dividerColor(for: colorScheme))

                HStack {
                    Text(budgetStore.readyToAssign > 0 ? "Ready to assign" : "Over-assigned")
                        .font(Typography.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    Spacer()
                    Text(CurrencyFormat.format(budgetStore.readyToAssign))
                        .font(Typography.envelopeAmount)
                        .foregroundColor(budgetStore.readyToAssign > 0 ? BrandColors.safe : BrandColors.overBudget)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(BrandColors.card(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(BrandColors.dividerColor(for: colorScheme), lineWidth: 1)
                )
        )
    }

    private var envelopeSummary: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Your envelopes")
                    .font(Typography.label)
                    .foregroundColor(BrandColors.primaryText(for: colorScheme))
                Spacer()
                Button("Edit") {
                    showingAddEnvelope = true
                }
                .font(Typography.link)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }

            VStack(spacing: 8) {
                ForEach(activeEnvelopes.prefix(6)) { envelope in
                    NavigationLink(value: envelope) {
                        DashboardEnvelopeRow(envelope: envelope)
                    }
                    .buttonStyle(.plain)
                }
            }

            if onboardingManager.shouldShowFirstSpendDemo(
                hasEnvelopes: !activeEnvelopes.isEmpty,
                hasTransactions: !budgetStore.transactions.isEmpty
            ), let firstEnvelope = activeEnvelopes.first {
                FirstSpendDemoOverlay(envelopeName: firstEnvelope.name) {
                    onboardingManager.dismissTapHint()
                    onboardingManager.markFirstSpendDemoCompleted()
                }
                .padding(.top, 4)
            }
        }
    }

    private var spendingNudge: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(BrandColors.sage)
                    .frame(width: 28, height: 28)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(BrandColors.softFill(for: colorScheme))
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Track spending from Envelopes")
                        .font(Typography.envelopeName)
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                    Text("Open Envelopes, then tap an envelope to enter a spend.")
                        .font(Typography.subtitle)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
            }

            Button {
                selectedTab = .envelopes
            } label: {
                Text("Open Envelopes")
                    .font(Typography.cta)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(BrandColors.sage)
                    .foregroundColor(BrandColors.cream)
                    .cornerRadius(8)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(BrandColors.card(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(BrandColors.dividerColor(for: colorScheme), lineWidth: 1)
                )
        )
    }

    private var totalLeftToSpend: Decimal {
        budgetStore.totalRemaining > 0 ? budgetStore.totalRemaining : 0
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let trimmedName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        let suffix = trimmedName.isEmpty ? "" : ", \(trimmedName)"
        switch hour {
        case 5..<12: return "Good morning\(suffix)"
        case 12..<17: return "Good afternoon\(suffix)"
        default: return "Good evening\(suffix)"
        }
    }
}

private struct DashboardEnvelopeRow: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.colorScheme) private var colorScheme
    let envelope: Envelope

    var body: some View {
        HStack(spacing: 12) {
            EnvelopeGlyph(color: Color(hex: envelope.colorHex) ?? BrandColors.sage, iconName: envelope.iconName)
                .frame(width: 34, height: 26)

            Text(envelope.name)
                .font(Typography.link)
                .foregroundColor(BrandColors.primaryText(for: colorScheme))
                .lineLimit(1)

            Spacer()

            Text(CurrencyFormat.format(budgetStore.remainingAmount(for: envelope)))
                .font(Typography.link)
                .foregroundColor(BrandColors.primaryText(for: colorScheme))

            Image(systemName: "chevron.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(BrandColors.card(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(BrandColors.dividerColor(for: colorScheme), lineWidth: 1)
                )
        )
    }
}

struct ReadyToAssignBanner: View {
    let amount: Decimal
    let periodDisplayName: String
    let isCurrentPeriod: Bool
    @Binding var showingAddIncome: Bool
    let onPreviousPeriod: () -> Void
    let onNextPeriod: () -> Void
    let onResetPeriod: () -> Void
    let colorScheme: ColorScheme

    var body: some View {
        VStack(spacing: 6) {
            // Period navigation row
            HStack(spacing: 12) {
                Button(action: onPreviousPeriod) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }

                Text(periodDisplayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                Button(action: onNextPeriod) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }

                if !isCurrentPeriod {
                    Button("Today") {
                        onResetPeriod()
                    }
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(BrandColors.sage)
                }
            }

            // Ready to Assign content
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(headerText)
                        .font(.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                    Text(CurrencyFormat.format(amount))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(amountColor)

                    if amount < 0 {
                        Text("Move money out of envelopes or add income")
                            .font(.caption2)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    }
                }

                Spacer()

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    showingAddIncome = true
                } label: {
                    Text("Add Income")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(BrandColors.cream)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(BrandColors.sage)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(BrandColors.background(for: colorScheme))
        .shadow(color: BrandColors.sage.opacity(0.06), radius: 2, y: 2)
    }

    private var headerText: String {
        amount < 0 ? "Over-assigned" : "Ready to Assign"
    }

    private var amountColor: Color {
        if amount > 0 {
            return BrandColors.safe
        } else if amount < 0 {
            return BrandColors.overBudget
        } else {
            return BrandColors.primaryText(for: colorScheme)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(BudgetStore())
        .environmentObject(OnboardingManager())
        .environmentObject(StoreManager())
}
