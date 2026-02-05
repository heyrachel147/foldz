import SwiftUI

/// Animated cash bills that emerge from an envelope during payment
struct CashAnimationView: View {
    let amount: Decimal
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            ForEach(0..<numberOfBills, id: \.self) { index in
                CashBill()
                    .offset(y: isAnimating ? -CGFloat(index * 15) - 30 : 0)
                    .opacity(isAnimating ? 1 : 0)
                    .animation(
                        .spring(response: 0.6, dampingFraction: 0.7)
                            .delay(Double(index) * 0.1),
                        value: isAnimating
                    )
            }
        }
        .onAppear {
            withAnimation {
                isAnimating = true
            }
        }
    }

    private var numberOfBills: Int {
        let amountValue = NSDecimalNumber(decimal: amount).doubleValue
        if amountValue >= 100 { return 5 }
        if amountValue >= 50 { return 4 }
        if amountValue >= 20 { return 3 }
        if amountValue >= 10 { return 2 }
        return 1
    }
}

struct CashBill: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.4, green: 0.8, blue: 0.4),
                        Color(red: 0.3, green: 0.7, blue: 0.3)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 80, height: 35)
            .overlay(
                HStack(spacing: 2) {
                    Text("💵")
                        .font(.system(size: 20))
                    Text("$")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
            )
            .shadow(color: .green.opacity(0.3), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    VStack(spacing: 50) {
        CashAnimationView(amount: 5)
        CashAnimationView(amount: 25)
        CashAnimationView(amount: 100)
    }
    .padding()
}
