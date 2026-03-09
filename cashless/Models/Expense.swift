import Foundation

struct Expense: Identifiable, Codable {
    var id: String
    var userId: String
    var name: String
    var amount: Int
    var categoryId: String
    var paymentDay: Int // 1-31
    var paymentMethod: PaymentMethod
    var contractStartDate: Date?
    var renewalDate: Date?
    var cancellationNote: String?
    var memo: String?
    var iconName: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String = UUID().uuidString,
        userId: String,
        name: String,
        amount: Int,
        categoryId: String,
        paymentDay: Int,
        paymentMethod: PaymentMethod = PaymentMethod(),
        contractStartDate: Date? = nil,
        renewalDate: Date? = nil,
        cancellationNote: String? = nil,
        memo: String? = nil,
        iconName: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.amount = amount
        self.categoryId = categoryId
        self.paymentDay = paymentDay
        self.paymentMethod = paymentMethod
        self.contractStartDate = contractStartDate
        self.renewalDate = renewalDate
        self.cancellationNote = cancellationNote
        self.memo = memo
        self.iconName = iconName
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var nextPaymentDate: Date {
        Date().nextPaymentDate(dayOfMonth: paymentDay)
    }

    var daysUntilPayment: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: nextPaymentDate).day ?? 0
    }
}
