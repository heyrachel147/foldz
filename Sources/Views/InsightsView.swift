//
//  InsightsView.swift
//  Foldz
//
//  Spending breakdown with a donut chart and category legend.
//  Matches contact-sheet spec (Spending / Trends toggle, $1,285 total example).
//

import SwiftUI

struct InsightsView: View {
    @EnvironmentObject var budgetStore: BudgetStore
    @Environment(\.colorScheme) private var colorScheme

    enum Tab: String, CaseIterable {
        case spending = "Spending"
        case trends = "Trends"
    }

    @State private var selectedTab: Tab = .spending

    var body: some View {
        VStack(spacing: 0) {
            // Tab toggle
            HStack(spacing: 0) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedTab = tab
                        }
                    } label: {
                        Text(tab.rawValue)
                            .font(Typography.link)
                            .foregroundColor(selectedTab == tab
                                ? BrandColors.primaryText(for: colorScheme)
                                : BrandColors.secondaryText(for: colorScheme))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                VStack {
                                    Spacer()
                                    if selectedTab == tab {
                                        Capsule()
                                            .fill(BrandColors.sage)
                                            .frame(height: 3)
                                    } else {
                                        Capsule()
                                            .fill(Color.clear)
                                            .frame(height: 3)
                                    }
                                }
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .background(BrandColors.background(for: colorScheme))

            Divider()
                .background(BrandColors.dividerColor(for: colorScheme))

            if selectedTab == .spending {
                SpendingTabView(colorScheme: colorScheme, budgetStore: budgetStore)
            } else {
                TrendsTabView(colorScheme: colorScheme)
            }
        }
        .background(BrandColors.background(for: colorScheme))
        .navigationTitle("Insights")
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Spending Tab

struct SpendingTabView: View {
    let colorScheme: ColorScheme
    @ObservedObject var budgetStore: BudgetStore

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Donut chart
                if totalSpent > 0 {
                    VStack(spacing: 16) {
                        DonutChartView(segments: chartSegments, total: totalSpent)
                            .frame(width: 200, height: 200)

                        Text("Total spent")
                            .font(Typography.caption)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                            .textCase(.uppercase)

                        Text(CurrencyFormat.format(totalSpent))
                            .font(Typography.heroNumber)
                            .foregroundColor(BrandColors.primaryText(for: colorScheme))
                    }
                    .padding(.top, 24)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "chart.pie")
                            .font(.system(size: 48))
                            .foregroundColor(BrandColors.mutedText(for: colorScheme))
                        Text("No spending data yet")
                            .font(Typography.body)
                            .foregroundColor(BrandColors.secondaryText(for: colorScheme))
                    }
                    .frame(height: 240)
                    .padding(.top, 24)
                }

                // Category breakdown
                if !categoryBreakdown.isEmpty {
                    VStack(spacing: 12) {
                        ForEach(categoryBreakdown, id: \.envelopeId) { item in
                            CategoryBreakdownRow(
                                name: item.name,
                                amount: item.amount,
                                percentage: item.percentage,
                                color: item.color,
                                colorScheme: colorScheme
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }

                Spacer(minLength: 24)
            }
        }
    }

    private var totalSpent: Decimal {
        budgetStore.transactions
            .filter { $0.isExpense && budgetStore.isInCurrentPeriod($0.date) }
            .reduce(Decimal(0)) { $0 + $1.amount }
    }

    private var categoryBreakdown: [CategoryItem] {
        let expenses = budgetStore.transactions
            .filter { $0.isExpense && budgetStore.isInCurrentPeriod($0.date) }

        var map: [UUID: (name: String, amount: Decimal, color: Color)] = [:]
        for env in budgetStore.envelopes {
            map[env.id] = (env.name, 0, Color(hex: env.colorHex) ?? BrandColors.sage)
        }

        for t in expenses {
            guard let envId = t.envelopeId, var entry = map[envId] else { continue }
            entry.amount += t.amount
            map[envId] = entry
        }

        let total = totalSpent
        return map
            .filter { $0.value.amount > 0 }
            .map { (envelopeId, entry) in
                let pct = total > 0 ? Double(truncating: (entry.amount / total * 100) as NSNumber) : 0
                return CategoryItem(
                    envelopeId: envelopeId,
                    name: entry.name,
                    amount: entry.amount,
                    percentage: Int(pct),
                    color: entry.color
                )
            }
            .sorted { $0.amount > $1.amount }
    }

    private var chartSegments: [DonutSegment] {
        categoryBreakdown.map { item in
            DonutSegment(
                value: Double(truncating: item.amount as NSNumber),
                color: item.color,
                label: item.name
            )
        }
    }
}

struct CategoryItem {
    let envelopeId: UUID
    let name: String
    let amount: Decimal
    let percentage: Int
    let color: Color
}

// MARK: - Donut Chart

struct DonutSegment {
    let value: Double
    let color: Color
    let label: String
}

struct DonutChartView: View {
    let segments: [DonutSegment]
    let total: Decimal

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outerRadius = min(size.width, size.height) / 2
            let innerRadius = outerRadius * 0.6
            let totalValue = segments.reduce(0) { $0 + $1.value }
            guard totalValue > 0 else { return }

            var startAngle = -90.0 // Start at top
            for segment in segments {
                let angleStep = (segment.value / totalValue) * 360.0
                let endAngle = startAngle + angleStep

                let path = Path { p in
                    p.move(to: center)
                    p.addArc(
                        center: center,
                        radius: outerRadius,
                        startAngle: .degrees(startAngle),
                        endAngle: .degrees(endAngle),
                        clockwise: false
                    )
                    p.addArc(
                        center: center,
                        radius: innerRadius,
                        startAngle: .degrees(endAngle),
                        endAngle: .degrees(startAngle),
                        clockwise: true
                    )
                    p.closeSubpath()
                }
                context.fill(path, with: .color(segment.color))
                startAngle = endAngle
            }
        }
        .frame(width: 200, height: 200)
    }
}

// MARK: - Category Breakdown Row

struct CategoryBreakdownRow: View {
    let name: String
    let amount: Decimal
    let percentage: Int
    let color: Color
    let colorScheme: ColorScheme

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)

            Text(name)
                .font(Typography.envelopeName)
                .foregroundColor(BrandColors.primaryText(for: colorScheme))

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(CurrencyFormat.format(amount))
                    .font(Typography.envelopeAmount)
                    .foregroundColor(BrandColors.primaryText(for: colorScheme))

                Text("\(percentage)%")
                    .font(Typography.caption)
                    .foregroundColor(BrandColors.secondaryText(for: colorScheme))
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(BrandColors.card(for: colorScheme))
        )
    }
}

// MARK: - Trends Tab

struct TrendsTabView: View {
    let colorScheme: ColorScheme

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 48))
                .foregroundColor(BrandColors.mutedText(for: colorScheme))

            Text("Trends coming soon")
                .font(Typography.body)
                .foregroundColor(BrandColors.secondaryText(for: colorScheme))

            Text("Track your spending patterns over time")
                .font(Typography.caption)
                .foregroundColor(BrandColors.mutedText(for: colorScheme))

            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    NavigationStack {
        InsightsView()
            .environmentObject(BudgetStore())
    }
}
