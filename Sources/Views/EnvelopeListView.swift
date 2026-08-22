import SwiftUI

struct EnvelopeListView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var onboardingManager: OnboardingManager
    @EnvironmentObject var storeManager: StoreManager
    @EnvironmentObject var reviewManager: ReviewRequestManager
    @Environment(\.colorScheme) private var colorScheme
    @Binding var showingAddEnvelope: Bool

    @State private var selectedEnvelopeForSpend: Envelope?
    @State private var selectedEnvelopeForEdit: Envelope?
    @State private var navigationPath = NavigationPath()

    private var activeEnvelopes: [Envelope] {
        budgetStore.envelopes.filter { !$0.isArchived }
    }

    var body: some View {
        List {
            // Onboarding hint card
            if let hint = onboardingManager.activeListHint, !activeEnvelopes.isEmpty {
                OnboardingHintCard(
                    icon: hint == .tapToSpend ? "hand.tap.fill" : "hand.draw.fill",
                    text: hint == .tapToSpend
                        ? "Tap any envelope to log a spend"
                        : "Swipe left on an envelope for more options",
                    tintColor: hint == .tapToSpend ? BrandColors.sage : BrandColors.overBudget,
                    animated: hint == .swipeForMore,
                    onDismiss: {
                        if hint == .tapToSpend {
                            onboardingManager.dismissTapHint()
                        } else {
                            onboardingManager.dismissSwipeHint()
                        }
                    }
                )
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if activeEnvelopes.isEmpty {
                EmptyEnvelopesView()
                    .listRowSeparator(.hidden)
                    .listRowBackground(BrandColors.background(for: colorScheme))
                    .listRowInsets(EdgeInsets(top: 32, leading: 24, bottom: 32, trailing: 24))
            } else {
                ForEach(activeEnvelopes) { envelope in
                    EnvelopeRow(envelope: envelope, colorScheme: colorScheme)
                        .listRowBackground(Color.clear)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                            selectedEnvelopeForSpend = envelope
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                budgetStore.deleteEnvelope(envelope)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                selectedEnvelopeForEdit = envelope
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(BrandColors.overBudget)

                            NavigationLink(value: envelope) {
                                Label("Details", systemImage: "info.circle")
                            }
                            .tint(BrandColors.sage)
                        }
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                }
            }

            // v2: "Start here" button for users who skip the welcome or
            // deep-link into the app with no envelopes yet.
            if budgetStore.envelopes.isEmpty {
                Button {
                    onboardingManager.welcomeSeen = false
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                        Text("Start here")
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(BrandColors.sage)
                    .foregroundColor(BrandColors.cream)
                    .cornerRadius(14)
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 12, leading: 24, bottom: 12, trailing: 24))
            } else {
                // Add Envelope card
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    showingAddEnvelope = true
                } label: {
                    AddEnvelopeCard()
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(BrandColors.background(for: colorScheme))
        .navigationDestination(for: Envelope.self) { envelope in
            EnvelopeDetailView(envelope: envelope)
        }
        .sheet(item: $selectedEnvelopeForSpend) { envelope in
            SpendSheet(envelope: envelope)
                .environmentObject(budgetStore)
                .environmentObject(onboardingManager)
                .environmentObject(storeManager)
                .environmentObject(reviewManager)
        }
        .sheet(item: $selectedEnvelopeForEdit) { envelope in
            EditEnvelopeView(envelope: envelope)
                .environmentObject(budgetStore)
        }
        .onChange(of: selectedEnvelopeForSpend) { _, newValue in
            if newValue != nil && !onboardingManager.tapHintDismissed {
                onboardingManager.dismissTapHint()
            }
        }
    }
}

struct AddEnvelopeCard: View {
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        HStack {
            Image(systemName: "plus.circle")
                .font(.system(size: 24))
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))

            Text("Add Envelope")
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))

            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 2, dash: [8, 4])
                )
                .foregroundColor(BrandColors.dividerStrong)
        )
    }
}

struct EnvelopeRow: View {
    @EnvironmentObject var budgetStore: BudgetStore
    let envelope: Envelope
    let colorScheme: ColorScheme

    var body: some View {
        VStack(spacing: 0) {
            // Main envelope body
            HStack(spacing: 12) {
                // Icon with shadow for depth
                ZStack {
                    Circle()
                        .fill(envelope.color.opacity(0.2))
                        .frame(width: 50, height: 50)
                        .shadow(color: envelope.color.opacity(0.3), radius: 4, x: 0, y: 2)

                    Image(systemName: envelope.iconName)
                        .font(.system(size: 22))
                        .foregroundColor(envelope.color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    // Envelope name
                    Text(envelope.name)
                        .font(.body)
                        .fontWeight(.semibold)
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    // Budget amount
                    HStack(spacing: 4) {
                        Text(CurrencyFormat.format(envelope.budgetedAmount))
                            .font(.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            .lineLimit(1)

                        if envelope.rolloverEnabled {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.caption2)
                                .foregroundColor(BrandColors.mutedText(for: colorScheme))
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    if warningState == .empty {
                        Text("Empty")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(BrandColors.empty)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(BrandColors.overBudgetSoft)
                            )
                    } else {
                        Text(remainingText)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(remainingColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }

                    Text(spentText)
                        .font(.caption2)
                        .foregroundColor(BrandColors.mutedText(for: colorScheme))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .layoutPriority(1)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 16)

            // Progress bar at bottom
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(BrandColors.divider)
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(progressColor)
                        .frame(width: geometry.size.width * CGFloat(min(usagePercent, 1.0)), height: 6)
                }
            }
            .frame(height: 6)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(BrandColors.card(for: colorScheme))
                .opacity(warningState == .empty ? 0.5 : 1.0)
                .shadow(color: envelope.color.opacity(0.2), radius: 6, x: 0, y: 3)
        )
    }

    private var spentAmount: Decimal {
        budgetStore.spentAmount(for: envelope.id)
    }

    private var remainingAmount: Decimal {
        budgetStore.remainingAmount(for: envelope)
    }

    private var usagePercent: Double {
        let budget = Double(truncating: envelope.budgetedAmount as NSNumber)
        guard budget > 0 else { return 0 }
        let spent = Double(truncating: spentAmount as NSNumber)
        return spent / budget
    }

    private var warningState: WarningState {
        if usagePercent >= 1.0 { return .empty }
        if usagePercent > 0.9 { return .edge }
        if usagePercent > 0.6 { return .caution }
        return .safe
    }

    private var remainingText: String {
        CurrencyFormat.format(remainingAmount)
    }

    private var remainingColor: Color {
        switch warningState {
        case .safe: return BrandColors.safe
        case .caution: return BrandColors.caution
        case .edge: return BrandColors.edge
        case .empty: return BrandColors.empty
        }
    }

    private var progressColor: Color {
        if warningState == .empty { return envelope.color.opacity(0.4) }
        return envelope.color
    }

    enum WarningState {
        case safe, caution, edge, empty
    }

    private var spentText: String {
        "\(CurrencyFormat.format(spentAmount, compact: true)) / \(CurrencyFormat.format(envelope.budgetedAmount, compact: true))"
    }
}

#Preview {
    NavigationStack {
        EnvelopeListView(showingAddEnvelope: .constant(false))
            .environmentObject(BudgetStore())
            .environmentObject(OnboardingManager())
            .environmentObject(StoreManager())
            .environmentObject(ReviewRequestManager())
    }
}

/// Empty-state shown when the user has zero envelopes.
/// Features the BrandMascot as a friendly nudge — replaces the generic
/// iOS ContentUnavailableView which screamed "default Apple placeholder".
struct EmptyEnvelopesView: View {
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        VStack(spacing: 16) {
            BrandMascot(.big)
                .frame(width: 88, height: 88)

            Text("No envelopes yet")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(BrandColors.primaryText(for: colorScheme))

            Text("Stuff your first envelope to start budgeting. Think categories like Groceries, Dining, Transport.")
                .font(.subheadline)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

#Preview("Empty state") {
    EmptyEnvelopesView()
        .padding()
        .background(BrandColors.cream)
}
