//
//  EnvelopeListView.swift
//  Foldz
//
//  Main envelope list — now with the Good morning greeting in the header
//  and refreshed empty state using MascotPose (placeholder until images provided).
//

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
            if let hint = onboardingManager.activeListHint(hasEnvelopes: !activeEnvelopes.isEmpty, hasTransactions: !budgetStore.transactions.isEmpty), !activeEnvelopes.isEmpty {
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
                EmptyEnvelopesView {
                    onboardingManager.welcomeSeen = true
                    showingAddEnvelope = true
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                }
                    .listRowSeparator(.hidden)
                    .listRowBackground(BrandColors.background(for: colorScheme))
                    .listRowInsets(EdgeInsets(top: 24, leading: 16, bottom: 24, trailing: 16))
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

            if !activeEnvelopes.isEmpty {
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

// MARK: - Add Envelope Card

struct AddEnvelopeCard: View {
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        HStack {
            Image(systemName: "plus.circle")
                .font(.system(size: 24))
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))

            Text("Add Envelope")
                .font(Typography.envelopeName)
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

// MARK: - Envelope Row

struct EnvelopeRow: View {
    @EnvironmentObject var budgetStore: BudgetStore
    let envelope: Envelope
    let colorScheme: ColorScheme

    var body: some View {
        VStack(spacing: 0) {
            // Main envelope body
            HStack(spacing: 12) {
                // Icon
                EnvelopeGlyph(color: Color(hex: envelope.colorHex) ?? BrandColors.sage, iconName: envelope.iconName)
                    .frame(width: 52, height: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text(envelope.name)
                        .font(Typography.envelopeName)
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    HStack(spacing: 4) {
                        Text(CurrencyFormat.format(envelope.budgetedAmount))
                            .font(Typography.budgetAmount)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            .lineLimit(1)

                        if envelope.rolloverEnabled {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(BrandColors.mutedText(for: colorScheme))
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    if warningState == .empty {
                        Text("Empty")
                            .font(Typography.link)
                            .foregroundColor(BrandColors.empty)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(BrandColors.overBudgetSoft)
                            )
                    } else {
                        Text(remainingText)
                            .font(Typography.envelopeAmount)
                            .foregroundColor(remainingColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }

                    Text(spentText)
                        .font(Typography.caption)
                        .foregroundColor(BrandColors.mutedText(for: colorScheme))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .layoutPriority(1)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 16)

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(BrandColors.dividerColor(for: colorScheme))
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(progressColor)
                        .frame(width: geometry.size.width * CGFloat(min(usagePercent, 1.0)), height: 6)
                }
            }
            .frame(height: 6)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(BrandColors.card(for: colorScheme))
                .opacity(warningState == .empty ? 0.5 : 1.0)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(BrandColors.dividerColor(for: colorScheme), lineWidth: 1)
                )
                .shadow(color: (Color(hex: envelope.colorHex) ?? BrandColors.sage).opacity(0.10), radius: 4, x: 0, y: 2)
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
        if warningState == .empty {
            return (Color(hex: envelope.colorHex) ?? BrandColors.sage).opacity(0.4)
        }
        return Color(hex: envelope.colorHex) ?? BrandColors.sage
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

/// Empty state — reuses mascot_peek animation (same as Onboarding 1).
/// Per spec: the mascot is already looking curiously into an open, apparently empty envelope,
/// which communicates "no envelopes yet" without a separate illustration.
struct EmptyEnvelopesView: View {
    @Environment(\.colorScheme) private var colorScheme
    var onCreateEnvelope: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            // mascot_peek: same animation as Onboarding 1 — curious mascot looking into empty envelope
            FoldzMascotAnimation(asset: .peek)
                .frame(height: 230)

            Text("No envelopes yet")
                .font(Typography.formHeader)
                .foregroundColor(BrandColors.primaryText(for: colorScheme))

            Text("Create your first envelope to start giving your money a place.")
                .font(Typography.subtitle)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

            if let onCreateEnvelope {
                Button {
                    onCreateEnvelope()
                } label: {
                    Text("Create your first envelope")
                        .font(Typography.cta)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(BrandColors.sage)
                        .foregroundColor(BrandColors.cream)
                        .cornerRadius(8)
                }
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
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

#Preview("Empty state") {
    EmptyEnvelopesView {}
        .padding()
        .background(BrandColors.cream)
}

struct EnvelopeGlyph: View {
    let color: Color
    let iconName: String

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let flapHeight = size.height * 0.48

            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .fill(color)

                Path { path in
                    path.move(to: CGPoint(x: 0, y: flapHeight))
                    path.addLine(to: CGPoint(x: size.width * 0.5, y: size.height * 0.72))
                    path.addLine(to: CGPoint(x: size.width, y: flapHeight))
                }
                .stroke(BrandColors.cream.opacity(0.32), lineWidth: 1)

                Path { path in
                    path.move(to: .zero)
                    path.addLine(to: CGPoint(x: size.width * 0.5, y: size.height * 0.48))
                    path.addLine(to: CGPoint(x: size.width, y: 0))
                }
                .fill(color.opacity(0.78))

                Image(systemName: iconName)
                    .font(.system(size: min(size.width, size.height) * 0.34, weight: .semibold))
                    .foregroundColor(BrandColors.cream.opacity(0.92))
                    .offset(y: size.height * 0.08)
            }
            .shadow(color: color.opacity(0.18), radius: 3, y: 2)
        }
        .aspectRatio(1.35, contentMode: .fit)
    }
}
