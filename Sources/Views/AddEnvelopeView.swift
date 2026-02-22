import SwiftUI

struct AddEnvelopeView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var budgetedAmount: String = ""
    @State private var selectedColor: String = "#4A8C6F"
    @State private var selectedIcon: String = "folder"

    private let colors = [
        "#4A8C6F", "#5C8A99", "#8B5A5A", "#6B5B95",
        "#D4A574", "#88B04B", "#F7CAC9", "#92A8D1",
        "#955251", "#B565A7", "#009B77", "#DD4124"
    ]

    private let icons = [
        "folder", "cart", "house", "car",
        "heart", "creditcard", "gamecontroller", "graduationcap",
        "briefcase", "airplane", "fork.knife", "dollarsign.circle"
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
                                .foregroundColor(.secondary)
                                .textCase(.uppercase)
                                .padding(.horizontal)
                                .padding(.top, 20)

                            VStack(spacing: 0) {
                                TextField("Name (e.g., Groceries)", text: $name)
                                    .padding()
                                    .background(Color(.systemBackground))

                                Divider()
                                    .padding(.leading)

                                HStack {
                                    Text("$")
                                    TextField("Amount", text: $budgetedAmount)
                                        .keyboardType(.decimalPad)
                                }
                                .padding()
                                .background(Color(.systemBackground))
                            }
                            .cornerRadius(10)
                            .padding(.horizontal)
                        }
                        .background(Color(.systemGroupedBackground))
                        .padding(.bottom, 20)
                    }

                    // Color picker outside Form
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Color")
                            .font(.caption)
                            .foregroundColor(.secondary)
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
                    .background(Color(.systemGroupedBackground))
                    .padding(.bottom, 20)

                    // Icon picker outside Form
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Icon")
                            .font(.caption)
                            .foregroundColor(.secondary)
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
                    .background(Color(.systemGroupedBackground))
                    .padding(.bottom, 20)

                    // Rollover toggle
                    VStack(spacing: 0) {
                        Toggle("Rollover leftover to next period", isOn: .constant(true))
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(10)
                            .padding(.horizontal)
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("New Envelope")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveEnvelope()
                    }
                    .fontWeight(.semibold)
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

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(Color(hex: color) ?? .green)
                .frame(width: 40, height: 40)
                .overlay(
                    Circle()
                        .stroke(Color.primary, lineWidth: isSelected ? 3 : 0)
                )
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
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

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color(hex: color)?.opacity(0.2) ?? .green.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: color) ?? .green)
            }
            .overlay(
                Circle()
                    .stroke(Color.primary, lineWidth: isSelected ? 2 : 0)
            )
        }
    }
}

#Preview {
    AddEnvelopeView()
        .environmentObject(BudgetStore())
}
