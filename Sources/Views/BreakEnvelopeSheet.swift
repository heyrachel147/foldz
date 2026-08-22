import SwiftUI

struct BreakEnvelopeSheet: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    let envelope: Envelope
    let spendAmount: Decimal
    let remaining: Decimal
    let onCancel: () -> Void
    let onReduceAmount: (Decimal) -> Void
    let onTransfer: (UUID) -> Void

    @State private var showingTransferSelector = false
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Warning icon
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.orange)
                    .padding(.top, 32)

                // Title (neutral, non-judgmental)
                Text("Break Envelope?")
                    .font(.title2)
                    .fontWeight(.bold)

                // Message (calm, factual)
                VStack(spacing: 8) {
                    Text("\(envelope.name) has \(CurrencyFormat.format(remaining)) left.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                    Text("This spend is \(CurrencyFormat.format(spendAmount)).")
                        .font(.body)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                }
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                .padding(.horizontal)

                Spacer()

                // Actions (3 options)
                VStack(spacing: 12) {
                    // Option 1: Cancel (primary - default action)
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onCancel()
                        dismiss()
                    }) {
                        Text("Cancel Spend")
                            .font(.body)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(BrandColors.softFill(for: colorScheme))
                            .foregroundColor(BrandColors.primaryText(for: colorScheme))
                            .cornerRadius(12)
                    }

                    // Option 2: Reduce amount (if remaining > 0)
                    if remaining > 0 {
                        Button(action: {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            onReduceAmount(remaining)
                        }) {
                            Text("Spend \(CurrencyFormat.format(remaining)) instead")
                                .font(.body)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(12)
                        }
                    }

                    // Option 3: Transfer/Cover
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        showingTransferSelector = true
                    }) {
                        Text("Cover with another envelope")
                            .font(.body)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange.opacity(0.1))
                            .foregroundColor(.orange)
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal)

                // Subtle premium hint for free users
                if !budgetStore.isPremium {
                    Button {
                        showingPaywall = true
                    } label: {
                        Text("Premium gives you more control over budgeting periods.")
                            .font(.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }

                Spacer().frame(height: 32)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .sheet(isPresented: $showingTransferSelector) {
            TransferSelectorSheet(
                targetEnvelope: envelope,
                amountNeeded: spendAmount - remaining,
                onSelect: { sourceEnvelopeId in
                    onTransfer(sourceEnvelopeId)
                    dismiss()
                }
            )
            .environmentObject(budgetStore)
        }
        .sheet(isPresented: $showingPaywall) {
            PaywallView()
                .environmentObject(storeManager)
        }
    }

}

// MARK: - Transfer Selector Sheet

struct TransferSelectorSheet: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    let targetEnvelope: Envelope
    let amountNeeded: Decimal
    let onSelect: (UUID) -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Move \(CurrencyFormat.format(amountNeeded)) from:")
                        .font(.subheadline)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }

                Section {
                    ForEach(availableEnvelopes) { envelope in
                        Button(action: {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            onSelect(envelope.id)
                        }) {
                            HStack {
                                // Icon
                                ZStack {
                                    Circle()
                                        .fill(envelope.color.opacity(0.2))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: envelope.iconName)
                                        .foregroundColor(envelope.color)
                                }

                                // Name
                                Text(envelope.name)
                                    .font(.body)
                                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                                Spacer()

                                // Remaining amount
                                Text(CurrencyFormat.format(remaining(for: envelope)))
                                    .font(.body)
                                    .fontWeight(.semibold)
                                    .foregroundColor(canCover(envelope) ? .green : BrandColors.secondaryText(for: colorScheme))
                            }
                        }
                        .disabled(!canCover(envelope))
                        .opacity(canCover(envelope) ? 1.0 : 0.5)
                    }
                }
            }
            .navigationTitle("Cover From")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var availableEnvelopes: [Envelope] {
        budgetStore.envelopes.filter {
            $0.id != targetEnvelope.id && !$0.isArchived
        }
    }

    private func remaining(for envelope: Envelope) -> Decimal {
        budgetStore.remainingAmount(for: envelope)
    }

    private func canCover(_ envelope: Envelope) -> Bool {
        remaining(for: envelope) >= amountNeeded
    }

}
