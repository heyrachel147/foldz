//
//  MoveMoneyView.swift
//  Foldz
//
//  Transfer money between envelopes. Simple 3-field UI:
//  From → To → Amount → Move CTA.
//  Matches contact-sheet spec.
//

import SwiftUI

struct MoveMoneyView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var fromEnvelope: Envelope?
    @State private var toEnvelope: Envelope?
    @State private var amountText: String = ""
    @State private var showingFromPicker = false
    @State private var showingToPicker = false
    @State private var showingSuccess = false

    private var activeEnvelopes: [Envelope] {
        budgetStore.envelopes.filter { !$0.isArchived }
    }

    private var amount: Decimal? {
        Decimal(string: amountText)
    }

    private var canMove: Bool {
        guard let amount = amount, amount > 0 else { return false }
        guard let from = fromEnvelope, fromEnvelope?.id != toEnvelope?.id else { return false }
        return budgetStore.remainingAmount(for: from) >= amount
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 32))
                        .foregroundColor(BrandColors.sage)

                    Text("Move money")
                        .font(Typography.formHeader)
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))

                    Text("Transfer funds between envelopes")
                        .font(Typography.subtitle)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                .padding(.top, 16)

                // Form fields
                VStack(spacing: 16) {
                    // From envelope
                    EnvelopePickerRow(
                        label: "From",
                        selectedEnvelope: fromEnvelope,
                        placeholder: "Select envelope",
                        colorScheme: colorScheme
                    ) {
                        showingFromPicker = true
                    }

                    // To envelope
                    EnvelopePickerRow(
                        label: "To",
                        selectedEnvelope: toEnvelope,
                        placeholder: "Select envelope",
                        colorScheme: colorScheme
                    ) {
                        showingToPicker = true
                    }

                    // Amount
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Amount")
                            .font(Typography.label)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            .textCase(.uppercase)

                        HStack {
                            Text(currencySymbol)
                                .font(Typography.body)
                                .foregroundColor(BrandColors.primaryText(for: colorScheme))

                            TextField("0.00", text: $amountText)
                                .keyboardType(.decimalPad)
                                .font(Typography.envelopeAmount)
                                .foregroundColor(BrandColors.primaryText(for: colorScheme))
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(BrandColors.inputFill(for: colorScheme))
                        )
                    }
                }
                .padding(.horizontal, 16)

                // Summary
                if let from = fromEnvelope, let amount = amount, amount > 0 {
                    HStack {
                        Text("\(currencySymbol)\(amountText) from \(from.name)")
                            .font(Typography.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                }

                Spacer()

                // CTA
                VStack(spacing: 12) {
                    Button {
                        executeMove()
                    } label: {
                        HStack {
                            Image(systemName: "arrow.right.circle.fill")
                            Text(amountText.isEmpty ? "Move money" : "Move \(currencySymbol)\(amountText)")
                        }
                        .font(Typography.cta)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(canMove ? BrandColors.sage : BrandColors.dotInactive)
                        .foregroundColor(BrandColors.cream)
                        .cornerRadius(14)
                    }
                    .disabled(!canMove)

                    Button("Cancel") {
                        dismiss()
                    }
                    .font(Typography.toolbarButton)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .background(BrandColors.background(for: colorScheme))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(Typography.toolbarButton)
                    .foregroundColor(BrandColors.sage)
                }
            }
            .sheet(isPresented: $showingFromPicker) {
                EnvelopePickerSheet(
                    title: "Move from",
                    selectedEnvelope: $fromEnvelope,
                    excludeEnvelopeId: toEnvelope?.id,
                    envelopes: activeEnvelopes
                )
            }
            .sheet(isPresented: $showingToPicker) {
                EnvelopePickerSheet(
                    title: "Move to",
                    selectedEnvelope: $toEnvelope,
                    excludeEnvelopeId: fromEnvelope?.id,
                    envelopes: activeEnvelopes
                )
            }
            .overlay {
                if showingSuccess {
                    MoveSuccessOverlay(amount: amount ?? 0, onDismiss: {
                        showingSuccess = false
                        dismiss()
                    })
                }
            }
        }
    }

    private var currencySymbol: String {
        Locale.autoupdatingCurrent.currencySymbol ?? "$"
    }

    private func executeMove() {
        guard let from = fromEnvelope,
              let to = toEnvelope,
              let amount = amount,
              amount > 0 else { return }

        budgetStore.addTransfer(fromEnvelopeId: from.id, toEnvelopeId: to.id, amount: amount)

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        showingSuccess = true
    }
}

// MARK: - Envelope Picker Row

struct EnvelopePickerRow: View {
    let label: String
    let selectedEnvelope: Envelope?
    let placeholder: String
    let colorScheme: ColorScheme
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(label)
                    .font(Typography.label)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    .textCase(.uppercase)
                    .frame(width: 60, alignment: .leading)

                if let env = selectedEnvelope {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color(hex: env.colorHex) ?? BrandColors.sage)
                            .frame(width: 24, height: 24)

                        Text(env.name)
                            .font(Typography.body)
                            .foregroundColor(BrandColors.primaryText(for: colorScheme))
                    }
                } else {
                    Text(placeholder)
                        .font(Typography.body)
                        .foregroundColor(BrandColors.mutedText(for: colorScheme))
                }

                Spacer()

                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 12))
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(BrandColors.inputFill(for: colorScheme))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Envelope Picker Sheet

struct EnvelopePickerSheet: View {
    let title: String
    @Binding var selectedEnvelope: Envelope?
    let excludeEnvelopeId: UUID?
    let envelopes: [Envelope]
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            List {
                ForEach(envelopes) { envelope in
                    Button {
                        selectedEnvelope = envelope
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(Color(hex: envelope.colorHex) ?? BrandColors.sage)
                                .frame(width: 32, height: 32)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(envelope.name)
                                    .font(Typography.envelopeName)
                                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                                Text(CurrencyFormat.format(budgetStore.remainingAmount(for: envelope)))
                                    .font(Typography.caption)
                                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            }

                            Spacer()

                            if selectedEnvelope?.id == envelope.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(BrandColors.sage)
                            }
                        }
                    }
                    .listRowBackground(BrandColors.card(for: colorScheme))
                }
            }
            .listStyle(.plain)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(Typography.toolbarButton)
                    .foregroundColor(BrandColors.sage)
                }
            }
        }
        .presentationDetents([.medium])
    }

    @EnvironmentObject var budgetStore: BudgetStore
}

// MARK: - Move Success Overlay

struct MoveSuccessOverlay: View {
    let amount: Decimal
    let onDismiss: () -> Void
    @State private var isVisible = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundColor(BrandColors.sage)

                Text("Moved!")
                    .font(Typography.formHeader)
                    .foregroundColor(BrandColors.primaryText(for: .light))

                Text("\(CurrencyFormat.format(amount)) transferred")
                    .font(Typography.body)
                    .foregroundColor(BrandColors.cream.opacity(0.8))
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(BrandColors.sage)
            )
        }
        .opacity(isVisible ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isVisible = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                onDismiss()
            }
        }
    }
}

#Preview {
    MoveMoneyView()
        .environmentObject(BudgetStore())
}
