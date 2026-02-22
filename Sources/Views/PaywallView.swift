import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL

    @State private var selectedProductId: String?
    @State private var showPrivacyPolicy = false

    private let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    private let manageSubscriptionsURL = URL(string: "https://apps.apple.com/account/subscriptions")!

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Header icon
                    ZStack {
                        Circle()
                            .fill(Color.green.opacity(0.15))
                            .frame(width: 80, height: 80)

                        Image(systemName: "star.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.green)
                    }
                    .padding(.top, 32)
                    .padding(.bottom, 20)

                    // Headline
                    Text("Foldz Premium")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .padding(.bottom, 8)

                    Text("Budget with more control.\nSupport independent development.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.bottom, 28)

                    // Feature list
                    VStack(spacing: 16) {
                        PaywallFeatureRow(
                            icon: "calendar.badge.clock",
                            color: .green,
                            title: "Advanced budget periods",
                            description: "Weekly & bi-weekly budgeting, aligned to your pay cycle"
                        )

                        PaywallFeatureRow(
                            icon: "calendar",
                            color: .blue,
                            title: "Choose your week start",
                            description: "Start weeks on Monday or Sunday"
                        )

                        PaywallFeatureRow(
                            icon: "square.and.arrow.up",
                            color: .purple,
                            title: "CSV export",
                            description: "Export your transactions to a spreadsheet"
                        )

                        PaywallFeatureRow(
                            icon: "heart.fill",
                            color: .pink,
                            title: "Support the developer",
                            description: "Help keep Foldz simple, private, and sustainable"
                        )
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 28)

                    // Subscription options (2 only)
                    VStack(spacing: 10) {
                        if let monthly = storeManager.monthlyProduct {
                            SubscriptionOptionCard(
                                label: "Monthly",
                                detail: "\(monthly.displayPrice)/month",
                                badge: "Recommended",
                                isSelected: selectedProductId == monthly.id
                            ) {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                selectedProductId = monthly.id
                            }
                        }

                        if let yearly = storeManager.yearlyProduct {
                            SubscriptionOptionCard(
                                label: "Yearly",
                                detail: "\(yearly.displayPrice)/year",
                                badge: "Best Value",
                                isSelected: selectedProductId == yearly.id
                            ) {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                selectedProductId = yearly.id
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .onAppear {
                        // Preselect monthly
                        if selectedProductId == nil {
                            selectedProductId = storeManager.monthlyProduct?.id
                        }
                    }

                    // Error message
                    if let error = storeManager.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.top, 8)
                            .padding(.horizontal, 24)
                    }

                    // Subscribe button + footer
                    VStack(spacing: 12) {
                        Button {
                            Task {
                                guard let productId = selectedProductId,
                                      let product = storeManager.products.first(where: { $0.id == productId })
                                else { return }
                                await storeManager.purchase(product)
                                if storeManager.isPremium {
                                    dismiss()
                                }
                            }
                        } label: {
                            HStack {
                                if storeManager.purchaseInProgress {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Upgrade to Premium")
                                }
                            }
                            .font(.system(size: 18, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(selectedProductId != nil ? Color.green : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                        }
                        .disabled(selectedProductId == nil || storeManager.purchaseInProgress)

                        // Not now
                        Button {
                            dismiss()
                        } label: {
                            Text("Not now")
                                .font(.callout)
                                .foregroundColor(.secondary)
                        }

                        // Footer message
                        Text("No ads. No tracking. Your data stays on your device.")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.top, 4)

                        // Restore purchases
                        Button {
                            Task {
                                await storeManager.restorePurchases()
                                if storeManager.isPremium {
                                    dismiss()
                                }
                            }
                        } label: {
                            Text("Restore Purchases")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }

                        // Legal links (in-app)
                        HStack(spacing: 16) {
                            Button {
                                openURL(termsURL)
                            } label: {
                                Text("Terms of Use")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }

                            Text("·").foregroundColor(.secondary)

                            Button {
                                showPrivacyPolicy = true
                            } label: {
                                Text("Privacy Policy")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.top, 4)

                        VStack(spacing: 6) {
                            Text("Subscriptions auto-renew unless canceled at least 24 hours before the end of the current period. Manage or cancel anytime in your Apple ID subscriptions settings.")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)

                            Button {
                                openURL(manageSubscriptionsURL)
                            } label: {
                                Text("Manage Subscriptions")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 16)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.secondary)
                }
            }
            .sheet(isPresented: $showPrivacyPolicy) {
                PrivacyPolicyView()
            }
        }
    }
}

// MARK: - Privacy Policy View

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Privacy Policy")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Last Updated: February 15, 2026")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    PrivacySection(title: "What We Collect") {
                        Text("Foldz collects NOTHING. All your data stays on your device.")
                            .font(.body)
                    }

                    PrivacySection(title: "Personal Information") {
                        Text("We do not collect your name, email, phone number, or any personal information.")
                    }

                    PrivacySection(title: "Financial Data") {
                        Text("We do not access, collect, or sync with your bank accounts, credit cards, or financial accounts.")
                    }

                    PrivacySection(title: "Location Data") {
                        Text("We do not track or collect your location information.")
                    }

                    PrivacySection(title: "Device Information") {
                        Text("We do not collect device identifiers, IP addresses, or advertising identifiers.")
                    }

                    PrivacySection(title: "Third-Party Services") {
                        Text("Foldz does not use analytics, crash reporting, advertising networks, or any third-party services that collect data.")
                    }

                    PrivacySection(title: "Subscriptions") {
                        Text("Payments are processed by Apple. We do not receive or store your payment information.")
                    }

                    PrivacySection(title: "Data Storage") {
                        Text("All data is stored locally on your device using iOS UserDefaults. We never transmit data to any server. Your device backups may include this data if iOS backups are enabled.")
                    }

                    Text("Contact us at support@foldz.app with questions.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top)
                }
                .padding(20)
            }
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct PrivacySection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            content()
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Subscription Option Card

private struct SubscriptionOptionCard: View {
    let label: String
    let detail: String
    var badge: String? = nil
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(label)
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)

                        if let badge {
                            Text(badge)
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule().fill(badge == "Best Value" ? Color.orange : Color.green)
                                )
                        }
                    }

                    Text(detail)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.green)
                } else {
                    Circle()
                        .strokeBorder(Color(.systemGray4), lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.green.opacity(0.08) : Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected ? Color.green.opacity(0.3) : Color.clear, lineWidth: 1.5)
            )
        }
    }
}

// MARK: - Feature Row

private struct PaywallFeatureRow: View {
    let icon: String
    let color: Color
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.12))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(nil)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .layoutPriority(1)

            Spacer()
        }
    }
}

#Preview {
    PaywallView()
        .environmentObject(StoreManager())
}
