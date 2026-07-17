import SwiftUI
import StoreKit

struct PaywallView: View {
    /// Why the paywall was opened. Drives the headline + sub-headline copy.
    enum Context {
        case generic
        case period     // user tapped a locked Weekly/Bi-weekly period
        case weekStart  // user tapped the locked Week Start day
        case export     // user tapped Export CSV

        var headline: String {
            switch self {
            case .generic:    return "Foldz Premium"
            case .period:     return "Get paid every 2 weeks?"
            case .weekStart:  return "Start weeks your way"
            case .export:     return "Your data, your way"
            }
        }

        var subheadline: String {
            switch self {
            case .generic:    return "Budget with more control.\nSupport independent development."
            case .period:     return "Foldz Premium matches your real pay cycle — weekly and bi-weekly periods."
            case .weekStart:  return "Choose Monday or Sunday for your week. Premium makes it yours."
            case .export:     return "Export every transaction to CSV anytime. Your budget, your files."
            }
        }
    }

    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL

    @State private var selectedProductId: String?
    @State private var hasAnimatedYearlyEntry = false

    let context: Context

    init(context: Context = .generic) {
        self.context = context
    }

    private let privacyURL = URL(string: "https://www.sparkbytdigital.com/apps/foldz/privacy/")!
    private let termsURL = URL(string: "https://www.sparkbytdigital.com/apps/foldz/terms/")!
    private let supportURL = URL(string: "https://www.sparkbytdigital.com/apps/foldz/support/")!

    private var selectedProduct: Product? {
        guard let selectedProductId else { return nil }
        return storeManager.products.first(where: { $0.id == selectedProductId })
    }

    private var subscribeButtonTitle: String {
        guard let selectedProduct else {
            return "Loading options..."
        }

        switch selectedProduct.id {
        case SubscriptionProduct.yearly.rawValue:
            return "Start Premium for \(selectedProduct.displayPrice)/year"
        case SubscriptionProduct.monthly.rawValue:
            return "Start Premium for \(selectedProduct.displayPrice)/month"
        case SubscriptionProduct.lifetime.rawValue:
            return "Unlock Lifetime for \(selectedProduct.displayPrice)"
        default:
            return "Subscribe"
        }
    }

    private var yearlyMonthlyEquivalentText: String? {
        guard let yearly = storeManager.yearlyProduct else { return nil }

        let yearlyAmount = NSDecimalNumber(decimal: yearly.price)
        let monthlyAmount = yearlyAmount.dividing(by: 12)

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.autoupdatingCurrent
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        guard let formatted = formatter.string(from: monthlyAmount) else {
            return nil
        }

        return "≈ \(formatted)/month"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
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

                    Text(context.headline)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .padding(.bottom, 8)

                    Text(context.subheadline)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.bottom, 28)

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

                    VStack(spacing: 10) {
                        if let yearly = storeManager.yearlyProduct {
                            SubscriptionOptionCard(
                                label: "Yearly",
                                detail: "\(yearly.displayPrice)/year",
                                subdetail: yearlyMonthlyEquivalentText,
                                badge: "Best Value",
                                isSelected: selectedProductId == yearly.id,
                                isFeatured: true,
                                isAnimatedIn: hasAnimatedYearlyEntry
                            ) {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                selectedProductId = yearly.id
                            }
                        }

                        if let monthly = storeManager.monthlyProduct {
                            SubscriptionOptionCard(
                                label: "Monthly",
                                detail: "\(monthly.displayPrice)/month",
                                subdetail: nil,
                                badge: "Flexible",
                                isSelected: selectedProductId == monthly.id,
                                isFeatured: false,
                                isAnimatedIn: true
                            ) {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                selectedProductId = monthly.id
                            }
                        }

                        if let lifetime = storeManager.lifetimeProduct {
                            SubscriptionOptionCard(
                                label: "Lifetime",
                                detail: "\(lifetime.displayPrice) one-time",
                                subdetail: nil,
                                badge: "One-time purchase",
                                isSelected: selectedProductId == lifetime.id,
                                isFeatured: false,
                                isAnimatedIn: true
                            ) {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                selectedProductId = lifetime.id
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .onAppear {
                        ensureDefaultSelection()

                        if !hasAnimatedYearlyEntry {
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                                hasAnimatedYearlyEntry = true
                            }
                        }
                    }
                    .onChange(of: storeManager.products.count) { _, _ in
                        ensureDefaultSelection()
                    }

                    if storeManager.hasAttemptedProductLoad && storeManager.products.isEmpty {
                        Text("Products unavailable. Please try again later.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                            .padding(.horizontal, 24)
                    }

                    if let error = storeManager.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.top, 8)
                            .padding(.horizontal, 24)
                    }

                    VStack(spacing: 12) {
                        Button {
                            Task {
                                guard let product = selectedProduct else { return }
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
                                    Text(subscribeButtonTitle)
                                }
                            }
                            .font(.system(size: 18, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(selectedProduct != nil ? Color.green : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                        }
                        .disabled(selectedProduct == nil || storeManager.purchaseInProgress)

                        Text("Cancel anytime in your Apple ID settings.")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        Button {
                            dismiss()
                        } label: {
                            Text("Not now")
                                .font(.callout)
                                .foregroundColor(.secondary)
                        }

                        Button {
                            Task {
                                let outcome = await storeManager.restorePurchases()
                                if case .restored = outcome {
                                    dismiss()
                                }
                            }
                        } label: {
                            Text("Restore Purchases")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }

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
                                openURL(privacyURL)
                            } label: {
                                Text("Privacy Policy")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }

                            Text("·").foregroundColor(.secondary)

                            Button {
                                openURL(supportURL)
                            } label: {
                                Text("Support")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.top, 4)

                        Text("No ads. No tracking. Your data stays on your device.")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.top, 2)

                        Text("Subscriptions auto-renew unless canceled at least 24 hours before the end of the current period.")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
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
        }
    }

    private func ensureDefaultSelection() {
        guard selectedProductId == nil else { return }
        selectedProductId = storeManager.yearlyProduct?.id ?? storeManager.monthlyProduct?.id ?? storeManager.lifetimeProduct?.id
    }
}

private struct SubscriptionOptionCard: View {
    let label: String
    let detail: String
    let subdetail: String?
    var badge: String? = nil
    let isSelected: Bool
    let isFeatured: Bool
    let isAnimatedIn: Bool
    let onTap: () -> Void

    @State private var pulse = false

    private var badgeColor: Color {
        switch badge {
        case "Best Value":
            return .orange
        case "Flexible":
            return .green
        case "One-time purchase":
            return .blue
        default:
            return .gray
        }
    }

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
                                .background(Capsule().fill(badgeColor))
                        }
                    }

                    Text(detail)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let subdetail {
                        Text(subdetail)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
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
                    .fill(cardFillColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(cardBorderColor, lineWidth: isFeatured ? 2 : 1.5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isFeatured ? Color.green.opacity(pulse ? 0.2 : 0.5) : .clear, lineWidth: 2)
            )
            .scaleEffect(cardScale)
            .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulse)
            .animation(.spring(response: 0.45, dampingFraction: 0.78), value: isAnimatedIn)
        }
        .onAppear {
            if isFeatured {
                pulse = true
            }
        }
    }

    private var cardFillColor: Color {
        if isFeatured {
            return Color.green.opacity(isSelected ? 0.14 : 0.08)
        }
        return isSelected ? Color.green.opacity(0.08) : Color(.secondarySystemBackground)
    }

    private var cardBorderColor: Color {
        if isFeatured {
            return Color.green.opacity(isSelected ? 0.7 : 0.45)
        }
        return isSelected ? Color.green.opacity(0.3) : Color.clear
    }

    private var cardScale: CGFloat {
        let featuredScale: CGFloat = isFeatured ? 1.02 : 1.0
        return featuredScale * (isFeatured && !isAnimatedIn ? 0.96 : 1.0)
    }
}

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
