import SwiftUI

struct ContentView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var onboardingManager: OnboardingManager
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var reviewManager = ReviewRequestManager()
    @State private var showingAddIncome = false
    @State private var showingAddEnvelope = false
    @State private var showingSettings = false
    @State private var showingIncomeList = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header with Period + Ready to Assign
                ReadyToAssignBanner(
                    amount: budgetStore.readyToAssign,
                    periodDisplayName: budgetStore.selectedPeriod.displayName,
                    isCurrentPeriod: budgetStore.isCurrentPeriod,
                    showingAddIncome: $showingAddIncome,
                    onPreviousPeriod: { budgetStore.selectPreviousPeriod() },
                    onNextPeriod: { budgetStore.selectNextPeriod() },
                    onResetPeriod: { budgetStore.selectCurrentPeriod() },
                    colorScheme: colorScheme
                )

                // Income hint
                if onboardingManager.shouldShowViewIncomeHint && !budgetStore.incomeRecords.isEmpty {
                    OnboardingHintCard(
                        icon: "dollarsign.circle.fill",
                        text: "Use + menu to view and edit your income",
                        tintColor: BrandColors.sage,
                        onDismiss: { onboardingManager.dismissViewIncomeHint() }
                    )
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                }

                // v2: first-spend demo overlay
                if onboardingManager.shouldShowFirstSpendDemo(
                    hasEnvelopes: !budgetStore.envelopes.isEmpty,
                    hasTransactions: !budgetStore.transactions.isEmpty
                ), let firstEnvelope = budgetStore.envelopes.first(where: { !$0.isArchived }) {
                    FirstSpendDemoOverlay(envelopeName: firstEnvelope.name) {
                        onboardingManager.dismissTapHint()
                        onboardingManager.markFirstSpendDemoCompleted()
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 6)
                }

                // Envelope List
                EnvelopeListView(showingAddEnvelope: $showingAddEnvelope)

            }
            .navigationTitle("Foldz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.body)
                            .foregroundColor(BrandColors.primaryText(for: colorScheme))
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            showingAddEnvelope = true
                        } label: {
                            Label("Add Envelope", systemImage: "folder.badge.plus")
                        }

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            showingAddIncome = true
                        } label: {
                            Label("Add Income", systemImage: "plus.circle")
                        }

                        Divider()

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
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
            .sheet(isPresented: $showingAddIncome) {
                AddIncomeView()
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
            .sheet(isPresented: $showingSettings) {
                SettingsView()
                    .environmentObject(budgetStore)
                    .environmentObject(storeManager)
            }
            .sheet(isPresented: Binding(
                get: { onboardingManager.shouldShowWelcome },
                set: { _ in }
            )) {
                WelcomeSheet(onDismiss: {
                    onboardingManager.dismissWelcome()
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
