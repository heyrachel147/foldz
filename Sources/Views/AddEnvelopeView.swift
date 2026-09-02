import SwiftUI

struct AddEnvelopeView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var name = ""
    @State private var budgetedAmount: String = ""
    @State private var selectedColor: String = BrandColors.categoryColors.first!
    @State private var selectedIcon: String = BrandColors.categoryIcons.first!
    @State private var setAmount: Bool = true

    private let colors = BrandColors.categoryColors

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Create a new envelope")
                                .font(Typography.formHeader)
                                .foregroundColor(BrandColors.primaryText(for: colorScheme))
                            Text("Give your money a purpose.")
                                .font(Typography.subtitle)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                        }
                        .padding(.top, 18)

                        TextField("Name your envelope", text: $name)
                            .font(Typography.bodyMedium)
                            .padding(.horizontal, 14)
                            .frame(height: 48)
                            .foregroundColor(BrandColors.primaryText(for: colorScheme))
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(BrandColors.card(for: colorScheme))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .strokeBorder(BrandColors.dividerColor(for: colorScheme), lineWidth: 1)
                                    )
                            )

                        HStack(spacing: 13) {
                            ForEach(colors, id: \.self) { color in
                                ColorButton(
                                    color: color,
                                    isSelected: selectedColor == color,
                                    action: {
                                        selectedColor = color
                                        if let index = colors.firstIndex(of: color),
                                           BrandColors.categoryIcons.indices.contains(index) {
                                            selectedIcon = BrandColors.categoryIcons[index]
                                        }
                                    }
                                )
                            }
                        }

                        VStack(spacing: 0) {
                            Toggle("Set amount (optional)", isOn: $setAmount)
                                .font(Typography.link)
                                .foregroundColor(BrandColors.primaryText(for: colorScheme))
                                .tint(BrandColors.sage)
                                .padding(.horizontal, 14)
                                .frame(height: 48)

                            if setAmount {
                                Divider()
                                    .background(BrandColors.dividerColor(for: colorScheme))
                                    .padding(.leading, 14)

                                HStack(spacing: 10) {
                                    Text("$")
                                        .font(Typography.body)
                                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                                    TextField("0.00", text: $budgetedAmount)
                                        .keyboardType(.decimalPad)
                                        .font(Typography.bodyMedium)
                                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                                }
                                .padding(.horizontal, 14)
                                .frame(height: 54)
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(BrandColors.card(for: colorScheme))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .strokeBorder(BrandColors.dividerColor(for: colorScheme), lineWidth: 1)
                                )
                        )

                        HStack {
                            Text("Reset")
                                .font(Typography.link)
                                .foregroundColor(BrandColors.primaryText(for: colorScheme))
                            Spacer()
                            Text(budgetStore.budgetPeriod.displayName)
                                .font(Typography.subtitle)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(BrandColors.mutedText(for: colorScheme))
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(BrandColors.card(for: colorScheme))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .strokeBorder(BrandColors.dividerColor(for: colorScheme), lineWidth: 1)
                                )
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }

                Button {
                    saveEnvelope()
                } label: {
                    Text("Create envelope")
                        .font(Typography.cta)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(isSaveDisabled ? BrandColors.dotInactive : BrandColors.sage)
                        .foregroundColor(BrandColors.cream)
                        .cornerRadius(8)
                }
                .disabled(isSaveDisabled)
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .background(BrandColors.page(for: colorScheme))
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
            }
        }
    }

    private var isSaveDisabled: Bool {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        (setAmount && !budgetedAmount.isEmpty && Decimal(string: budgetedAmount) == nil)
    }

    private func saveEnvelope() {
        let amount = setAmount ? (Decimal(string: budgetedAmount) ?? 0) : 0

        budgetStore.createEnvelope(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            budgetedAmount: amount,
            colorHex: selectedColor,
            iconName: selectedIcon
        )
        dismiss()
    }
}

struct ColorButton: View {
    let color: String
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: action) {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(hex: color) ?? .green)
                .frame(width: 34, height: 34)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(BrandColors.primaryText(for: colorScheme), lineWidth: isSelected ? 2 : 0)
                )
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(BrandColors.cream)
                        .opacity(isSelected ? 1 : 0)
                )
        }
    }
}

struct IconButton: View {
    let icon: String
    let color: String
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color(hex: color)?.opacity(0.2) ?? BrandColors.sage.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: color) ?? BrandColors.sage)

                if isSelected {
                    Circle()
                        .stroke(BrandColors.sage, lineWidth: 2)
                }
            }
        }
    }
}

#Preview {
    AddEnvelopeView()
        .environmentObject(BudgetStore())
}
