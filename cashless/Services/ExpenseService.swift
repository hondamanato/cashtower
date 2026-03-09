import Foundation
import FirebaseFirestore
import Combine

@MainActor
class ExpenseService: ObservableObject {
    static let shared = ExpenseService()

    @Published var expenses: [Expense] = []

    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?

    private init() {}

    // MARK: - Real-time Listener

    func startListening(for userId: String) {
        stopListening()

        listener = db.collection("users")
            .document(userId)
            .collection("expenses")
            .order(by: "paymentDay")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }

                if let error = error {
                    print("Error listening to expenses: \(error)")
                    return
                }

                guard let documents = snapshot?.documents else { return }

                self.expenses = documents.compactMap { doc -> Expense? in
                    self.parseExpense(from: doc)
                }
            }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    private func parseExpense(from document: DocumentSnapshot) -> Expense? {
        guard let data = document.data() else { return nil }

        let paymentMethodData = data["paymentMethod"] as? [String: Any] ?? [:]
        let paymentMethodType = PaymentMethodType(rawValue: paymentMethodData["type"] as? String ?? "credit_card") ?? .creditCard
        let paymentMethod = PaymentMethod(
            type: paymentMethodType,
            detail: paymentMethodData["detail"] as? String
        )

        return Expense(
            id: document.documentID,
            userId: data["userId"] as? String ?? "",
            name: data["name"] as? String ?? "",
            amount: data["amount"] as? Int ?? 0,
            categoryId: data["categoryId"] as? String ?? "",
            paymentDay: data["paymentDay"] as? Int ?? 1,
            paymentMethod: paymentMethod,
            contractStartDate: (data["contractStartDate"] as? Timestamp)?.dateValue(),
            renewalDate: (data["renewalDate"] as? Timestamp)?.dateValue(),
            cancellationNote: data["cancellationNote"] as? String,
            memo: data["memo"] as? String,
            iconName: data["iconName"] as? String,
            createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date(),
            updatedAt: (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
        )
    }

    // MARK: - CRUD Operations

    func fetchExpenses(for userId: String) async throws {
        let snapshot = try await db.collection("users")
            .document(userId)
            .collection("expenses")
            .order(by: "paymentDay")
            .getDocuments()

        self.expenses = snapshot.documents.compactMap { doc -> Expense? in
            parseExpense(from: doc)
        }
    }

    func addExpense(_ expense: Expense) async throws {
        let expenseRef = db.collection("users")
            .document(expense.userId)
            .collection("expenses")
            .document(expense.id)

        let data = expenseToData(expense)
        try await expenseRef.setData(data)
    }

    func updateExpense(_ expense: Expense) async throws {
        let expenseRef = db.collection("users")
            .document(expense.userId)
            .collection("expenses")
            .document(expense.id)

        var updatedExpense = expense
        updatedExpense.updatedAt = Date()

        let data = expenseToData(updatedExpense)
        try await expenseRef.setData(data, merge: true)
    }

    func deleteExpense(_ expense: Expense) async throws {
        let expenseRef = db.collection("users")
            .document(expense.userId)
            .collection("expenses")
            .document(expense.id)

        try await expenseRef.delete()
    }

    private func expenseToData(_ expense: Expense) -> [String: Any] {
        var data: [String: Any] = [
            "userId": expense.userId,
            "name": expense.name,
            "amount": expense.amount,
            "categoryId": expense.categoryId,
            "paymentDay": expense.paymentDay,
            "paymentMethod": [
                "type": expense.paymentMethod.type.rawValue,
                "detail": expense.paymentMethod.detail ?? ""
            ],
            "createdAt": Timestamp(date: expense.createdAt),
            "updatedAt": Timestamp(date: expense.updatedAt)
        ]

        if let contractStartDate = expense.contractStartDate {
            data["contractStartDate"] = Timestamp(date: contractStartDate)
        }
        if let renewalDate = expense.renewalDate {
            data["renewalDate"] = Timestamp(date: renewalDate)
        }
        if let cancellationNote = expense.cancellationNote {
            data["cancellationNote"] = cancellationNote
        }
        if let memo = expense.memo {
            data["memo"] = memo
        }
        if let iconName = expense.iconName {
            data["iconName"] = iconName
        }

        return data
    }

    // MARK: - Computed Properties

    func totalAmount(for userId: String) -> Int {
        expenses.filter { $0.userId == userId }.reduce(0) { $0 + $1.amount }
    }

    func upcomingExpenses(for userId: String, days: Int = 7) -> [Expense] {
        let filtered = expenses.filter { $0.userId == userId }
        return filtered
            .filter { $0.daysUntilPayment <= days && $0.daysUntilPayment >= 0 }
            .sorted { $0.daysUntilPayment < $1.daysUntilPayment }
    }

    func expenses(byCategory categoryId: String, userId: String) -> [Expense] {
        expenses.filter { $0.userId == userId && $0.categoryId == categoryId }
    }

    func expenses(sortedByPaymentDay userId: String) -> [Expense] {
        expenses.filter { $0.userId == userId }.sorted { $0.paymentDay < $1.paymentDay }
    }
}
