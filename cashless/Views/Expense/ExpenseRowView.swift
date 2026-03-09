import SwiftUI

struct ExpenseRowView: View {
    let expense: Expense
    let category: Category?

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(category?.color.opacity(0.15) ?? Color.gray.opacity(0.15))
                    .frame(width: 50, height: 50)
                Image(systemName: expense.iconName ?? category?.iconName ?? "circle")
                    .font(.title3)
                    .foregroundStyle(category?.color ?? .gray)
            }

            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.name)
                    .font(.headline)

                HStack(spacing: 8) {
                    Label("\(expense.paymentDay)日", systemImage: "calendar")
                    if let categoryName = category?.name {
                        Text(categoryName)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(category?.color.opacity(0.1) ?? Color.gray.opacity(0.1))
                            .cornerRadius(4)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            // Amount
            Text(expense.amount.currencyFormatted)
                .font(.headline)
                .foregroundStyle(Theme.primary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let expense = Expense(
        userId: "user1",
        name: "Netflix",
        amount: 1490,
        categoryId: "subscription",
        paymentDay: 15,
        iconName: "play.tv"
    )

    return ExpenseRowView(
        expense: expense,
        category: Category.defaultCategories.first
    )
    .padding()
}
