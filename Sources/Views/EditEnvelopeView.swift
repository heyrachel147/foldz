import SwiftUI

struct EditEnvelopeView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss

    let envelope: Envelope

    @State private var name: String
    @State private var budgetedAmount: String
    @State private var selectedColor: String
    @State private var selectedIcon: String
    @State private var rolloverEnabled: Bool

    init(envelope: Envelope) {
        self.envelope = envelope
        _name = State(initialValue: envelope.name)
        _budgetedAmount = State(initialValue: "\(envelope.budgetedAmount)")
        _selectedColor = State(initialValue: envelope.colorHex)
        _selectedIcon = State(initialValue: envelope.iconName)
        _rolloverEnabled = State(initialValue: envelope.rolloverEnabled)
    }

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
                                TextField("Name", text: $name)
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
                        Toggle("Rollover leftover to next period", isOn: $rolloverEnabled)
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(10)
                            .padding(.horizontal)
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Edit Envelope")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty || budgetedAmount.isEmpty)
                }
            }
        }
    }

    private func saveChanges() {
        guard let amount = Decimal(string: budgetedAmount) else { return }

        var updatedEnvelope = envelope
        updatedEnvelope.name = name
        updatedEnvelope.budgetedAmount = amount
        updatedEnvelope.colorHex = selectedColor
        updatedEnvelope.iconName = selectedIcon
        updatedEnvelope.rolloverEnabled = rolloverEnabled

        budgetStore.updateEnvelope(updatedEnvelope)
        dismiss()
    }
}

#Preview {
    EditEnvelopeView(envelope: Envelope(name: "Groceries", budgetedAmount: 500))
        .environmentObject(BudgetStore())
}
