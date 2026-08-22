import SwiftUI

struct AddEnvelopeView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var name = ""
    @State private var budgetedAmount: String = ""
    @State private var selectedColor: String = BrandColors.categoryColors.first!
    @State private var selectedIcon: String = BrandColors.categoryIcons.first!

    private let colors = BrandColors.categoryColors

    private let icons = [
        "folder.fill", "cart.fill", "house.fill", "car.fill",
        "heart.fill", "creditcard.fill", "gamecontroller.fill", "graduationcap.fill",
        "briefcase.fill", "airplane", "fork.knife", "dollarsign.circle.fill"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Form section for text inputs
                    VStack(spacing: 0) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Envelope Details")
                                .font(.caption)
                                .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                                .textCase(.uppercase)
                                .padding(.horizontal)
                                .padding(.top, 20)

                            VStack(spacing: 0) {
                                TextField("Name (e.g., Groceries)", text: $name)
                                    .padding()
                                    .foregroundColor(BrandColors.primaryText(for: colorScheme))
                                    .background(BrandColors.inputFill(for: colorScheme))

                                Divider()
                                    .background(BrandColors.dividerColor(for: colorScheme))
                                    .padding(.leading)

                                HStack {
                                    Text("$")
                                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                                    TextField("Amount", text: $budgetedAmount)
                                        .keyboardType(.decimalPad)
                                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
                                }
                                .padding()
                                .background(BrandColors.inputFill(for: colorScheme))
                            }
                            .cornerRadius(10)
                            .padding(.horizontal)
                        }
                        .background(BrandColors.page(for: colorScheme))
                        .padding(.bottom, 20)
                    }

                    // Color picker outside Form
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Color")
                            .font(.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            .textCase(.uppercase)
                            .padding(.horizontal)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 16) {
                            ForEach(colors, id: \.self) { color in
                                ColorButton(
                                    color: color,
                                    isSelected: selectedColor == color,
                                    action: { selectedColor = color }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 16)
                    .background(BrandColors.page(for: colorScheme))
                    .padding(.bottom, 20)

                    // Icon picker outside Form
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Icon")
                            .font(.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            .textCase(.uppercase)
                            .padding(.horizontal)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 16) {
                            ForEach(icons, id: \.self) { icon in
                                IconButton(
                                    icon: icon,
                                    color: selectedColor,
                                    isSelected: selectedIcon == icon,
                                    action: { selectedIcon = icon }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 16)
                    .background(BrandColors.page(for: colorScheme))
                    .padding(.bottom, 20)

                    // Rollover toggle
                    VStack(spacing: 0) {
                        Toggle("Rollover leftover to next period", isOn: .constant(true))
                            .padding()
                            .tint(BrandColors.sage)
                            .background(BrandColors.inputFill(for: colorScheme))
                            .cornerRadius(10)
                            .padding(.horizontal)
                    }
                    .background(BrandColors.page(for: colorScheme))
                }
            }
            .background(BrandColors.page(for: colorScheme))
            .navigationTitle("New Envelope")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveEnvelope()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(BrandColors.sage)
                    .disabled(name.isEmpty || budgetedAmount.isEmpty)
                }
            }
        }
    }

    private func saveEnvelope() {
        guard let amount = Decimal(string: budgetedAmount) else { return }

        budgetStore.createEnvelope(
            name: name,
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
            Circle()
                .fill(Color(hex: color) ?? .green)
                .frame(width: 40, height: 40)
                .overlay(
                    Circle()
                        .stroke(BrandColors.primaryText(for: colorScheme), lineWidth: isSelected ? 3 : 0)
                )
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(BrandColors.primaryText(for: colorScheme))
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
