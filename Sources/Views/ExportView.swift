import SwiftUI

struct ExportView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var csvURL: URL?
    @State private var isGenerating = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                // Icon
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.15))
                        .frame(width: 80, height: 80)

                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 36))
                        .foregroundColor(.blue)
                }

                // Headline
                Text("Export Transactions")
                    .font(.system(size: 24, weight: .bold, design: .rounded))

                Text("Export your transactions for the current period as a CSV file.")
                    .font(.subheadline)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                // Period info
                VStack(spacing: 4) {
                    Text("Current Period")
                        .font(.caption)
                        .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    Text(budgetStore.selectedPeriod.displayName)
                        .font(.headline)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(BrandColors.card(for: colorScheme))
                )
                .padding(.horizontal, 24)

                // Transaction count
                let transactionCount = periodTransactions.count
                Text("\(transactionCount) transaction\(transactionCount == 1 ? "" : "s") to export")
                    .font(.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))

                Spacer()
                Spacer()

                // Export button
                if let csvURL {
                    ShareLink(item: csvURL) {
                        Text("Share CSV")
                            .font(.system(size: 18, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                    }
                    .padding(.horizontal, 24)
                } else {
                    Button {
                        generateCSV()
                    } label: {
                        HStack {
                            if isGenerating {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Generate CSV")
                            }
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(transactionCount > 0 ? BrandColors.sage : BrandColors.sageMuted)
                        .foregroundColor(.white)
                        .cornerRadius(14)
                    }
                    .disabled(transactionCount == 0 || isGenerating)
                    .padding(.horizontal, 24)
                }

                Spacer().frame(height: 16)
            }
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        cleanupTempFile()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onDisappear {
                cleanupTempFile()
            }
        }
    }

    // MARK: - Helpers

    private var periodTransactions: [Transaction] {
        budgetStore.transactions.filter { budgetStore.isInCurrentPeriod($0.date) }
    }

    private func generateCSV() {
        isGenerating = true

        let transactions = periodTransactions
        var csv = "Date,Time,Envelope,Type,Amount,Note\n"

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"

        for transaction in transactions {
            let date = dateFormatter.string(from: transaction.date)
            let time = timeFormatter.string(from: transaction.date)
            let envelopeName = csvEscape(budgetStore.envelopes.first(where: { $0.id == transaction.envelopeId })?.name ?? "Unknown")
            let type = transaction.type.rawValue.capitalized
            let amount = String(format: "%.2f", Double(truncating: transaction.amount as NSNumber))
            let note = csvEscape(transaction.note ?? "")

            csv += "\(date),\(time),\(envelopeName),\(type),\(amount),\(note)\n"
        }

        // Write to temp file
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = "Foldz_\(budgetStore.selectedPeriod.displayName.replacingOccurrences(of: " ", with: "_")).csv"
        let fileURL = tempDir.appendingPathComponent(fileName)

        do {
            try csv.write(to: fileURL, atomically: true, encoding: .utf8)
            csvURL = fileURL
        } catch {
            print("Failed to write CSV: \(error)")
        }

        isGenerating = false
    }

    private func csvEscape(_ value: String) -> String {
        let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
        if escaped.contains(",") || escaped.contains("\"") || escaped.contains("\n") {
            return "\"\(escaped)\""
        }
        return escaped
    }

    private func cleanupTempFile() {
        if let url = csvURL {
            try? FileManager.default.removeItem(at: url)
        }
    }
}

#Preview {
    ExportView()
        .environmentObject(BudgetStore())
}
