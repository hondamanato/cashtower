import SwiftUI

struct MonthlyTotalCard: View {
    let amount: Int

    private var currentMonth: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "M月"
        return formatter.string(from: Date())
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("\(currentMonth)の固定支出")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.9))
                Spacer()
                Image(systemName: "calendar")
                    .foregroundStyle(.white.opacity(0.7))
            }

            HStack(alignment: .firstTextBaseline) {
                Text(amount.currencyFormatted)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Theme.primary, Theme.primaryDark],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: Theme.primary.opacity(0.3), radius: 10, y: 5)
    }
}

#Preview {
    MonthlyTotalCard(amount: 45800)
        .padding()
}
