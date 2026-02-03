import SwiftUI

struct EnvelopeListView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Binding var showingAddEnvelope: Bool

    var body: some View {
        List {
            // Summary Section
            Section {
                BudgetSummaryRow(
                    totalBudgeted: budgetStore.totalBudgeted,
                    totalSpent: budgetStore.totalSpent,
                    totalRemaining: budgetStore.totalRemaining
                )
            }

            // Envelopes Section
            Section {
                if budgetStore.envelopes.filter({ !$0.isArchived }).isEmpty {
                    ContentUnavailableView(
                        "No Envelopes",
                        systemImage: "folder.badge.plus",
                        description: Text("Tap the + button to create your first envelope")
                    )
                } else {
                    ForEach(budgetStore.envelopes.filter { !$0.isArchived }) { envelope in
                        NavigationLink {
                            EnvelopeDetailView(envelope: envelope)
                        } label: {
                            EnvelopeRow(envelope: envelope)
                        }
                    }
                    .onDelete(perform: deleteEnvelopes)
                }
            } header: {
                HStack {
                    Text("Envelopes")
                    Spacer()
                    Button(action: { showingAddEnvelope = true }) {
                        Image(systemName: "plus.circle.fill")
                    }
                    .font(.title3)
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func deleteEnvelopes(at offsets: IndexSet) {
        let activeEnvelopes = budgetStore.envelopes.filter { !$0.isArchived }
        for index in offsets {
            let envelope = activeEnvelopes[index]
            budgetStore.deleteEnvelope(envelope)
        }
    }
}

struct BudgetSummaryRow: View {
    let totalBudgeted: Decimal
    let totalSpent: Decimal
    let totalRemaining: Decimal

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                SummaryItem(title: "Budgeted", amount: totalBudgeted, color: .primary)
                Divider()
                SummaryItem(title: "Spent", amount: totalSpent, color: .red)
                Divider()
                SummaryItem(title: "Remaining", amount: totalRemaining, color: .green)
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemGray5))

                    RoundedRectangle(cornerRadius: 4)
                        .fill(progressColor)
                        .frame(width: progressWidth(in: geometry.size.width))
                }
            }
            .frame(height: 8)
        }
    }

    private var progress: Decimal {
        guard totalBudgeted > 0 else { return 0 }
        return totalSpent / totalBudgeted
    }

    private var progressWidth: (CGFloat) -> CGFloat {
        { width in
            let progressValue = NSDecimalNumber(decimal: progress).doubleValue
            return width * CGFloat(min(progressValue, 1.0))
        }
    }

    private var progressColor: Color {
        let progressValue = NSDecimalNumber(decimal: progress).doubleValue
        if progressValue > 1.0 {
            return .red
        } else if progressValue > 0.8 {
            return .orange
        } else {
            return .green
        }
    }
}

struct SummaryItem: View {
    let title: String
    let amount: Decimal
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(formatCurrency(amount))
                .font(.headline)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
}

struct EnvelopeRow: View {
    let envelope: Envelope

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(envelope.color.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: envelope.iconName)
                    .font(.system(size: 20))
                    .foregroundColor(envelope.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(envelope.name)
                    .font(.body)

                HStack {
                    Text("Budget: \(formatCurrency(envelope.budgetedAmount))")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if envelope.rolloverEnabled {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(remainingText)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(remainingColor)

                Text(spentText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private var spentAmount: Decimal {
        // Calculate from transactions - will be implemented when we have proper filtering
        0
    }

    private var remainingAmount: Decimal {
        envelope.budgetedAmount - spentAmount
    }

    private var remainingText: String {
        formatCurrency(remainingAmount)
    }

    private var remainingColor: Color {
        if remainingAmount < 0 {
            return .red
        } else if remainingAmount == 0 {
            return .orange
        } else {
            return .green
        }
    }

    private var spentText: String {
        "Spent \(formatCurrency(spentAmount))"
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
}

#Preview {
    NavigationStack {
        EnvelopeListView(showingAddEnvelope: .constant(false))
            .environmentObject(BudgetStore())
    }
}
