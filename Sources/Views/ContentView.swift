import SwiftUI

struct ContentView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @State private var showingAddEnvelope = false
    @State private var showingAddIncome = false
    @State private var showingAddExpense = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header with Ready to Assign
                ReadyToAssignBanner(
                    amount: budgetStore.readyToAssign,
                    showingAddIncome: $showingAddIncome
                )

                // Envelope List
                EnvelopeListView(showingAddEnvelope: $showingAddEnvelope)
            }
            .navigationTitle("Foldz")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        showingAddExpense = true
                    }) {
                        Image(systemName: "minus.circle")
                    }
                }
            }
            .sheet(isPresented: $showingAddEnvelope) {
                AddEnvelopeView()
            }
            .sheet(isPresented: $showingAddIncome) {
                AddIncomeView()
            }
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView()
            }
        }
    }
}

struct ReadyToAssignBanner: View {
    let amount: Decimal
    @Binding var showingAddIncome: Bool

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Ready to Assign")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Button("Add Income") {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    showingAddIncome = true
                }
                .font(.subheadline)
                .fontWeight(.medium)
            }

            Text(formatCurrency(amount))
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(amountColor)
        }
        .padding()
        .background(Color(.systemBackground))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 2)
    }

    private var amountColor: Color {
        if amount > 0 {
            return .green
        } else if amount < 0 {
            return .red
        } else {
            return .primary
        }
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
}

#Preview {
    ContentView()
        .environmentObject(BudgetStore())
}
