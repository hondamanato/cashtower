import SwiftUI

struct UpcomingPaymentsCard: View {
    let expenses: [Expense]
    @StateObject private var categoryService = CategoryService.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("直近の支払い予定")
                    .font(.headline)
                Spacer()
                Text("7日以内")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if expenses.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle")
                            .font(.largeTitle)
                            .foregroundStyle(Theme.primary)
                        Text("直近の支払いはありません")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 20)
                    Spacer()
                }
            } else {
                ForEach(expenses) { expense in
                    UpcomingPaymentRow(
                        expense: expense,
                        category: categoryService.category(for: expense.categoryId)
                    )

                    if expense.id != expenses.last?.id {
                        Divider()
                    }
                }
            }
        }
        .cardStyle()
    }
}

struct UpcomingPaymentRow: View {
    let expense: Expense
    let category: Category?

    var body: some View {
        HStack(spacing: 12) {
            // Category Icon
            ZStack {
                Circle()
                    .fill(category?.color.opacity(0.15) ?? Color.gray.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: expense.iconName ?? category?.iconName ?? "circle")
                    .foregroundStyle(category?.color ?? .gray)
            }

            // Name and Days
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.name)
                    .font(.subheadline)
                    .fontWeight(.medium)

                HStack(spacing: 4) {
                    if expense.daysUntilPayment == 0 {
                        Text("今日")
                            .foregroundStyle(.red)
                    } else if expense.daysUntilPayment == 1 {
                        Text("明日")
                            .foregroundStyle(.orange)
                    } else {
                        Text("\(expense.daysUntilPayment)日後")
                            .foregroundStyle(.secondary)
                    }

                    Text("• \(expense.paymentDay)日")
                        .foregroundStyle(.secondary)
                }
                .font(.caption)
            }

            Spacer()

            // Amount
            Text(expense.amount.currencyFormatted)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    let sampleExpenses = [
        Expense(
            userId: "user1",
            name: "Netflix",
            amount: 1490,
            categoryId: "subscription",
            paymentDay: Calendar.current.component(.day, from: Date()) + 1,
            iconName: "play.tv"
        ),
        Expense(
            userId: "user1",
            name: "Spotify",
            amount: 980,
            categoryId: "subscription",
            paymentDay: Calendar.current.component(.day, from: Date()) + 3,
            iconName: "music.note"
        )
    ]

    return UpcomingPaymentsCard(expenses: sampleExpenses)
        .padding()
}
