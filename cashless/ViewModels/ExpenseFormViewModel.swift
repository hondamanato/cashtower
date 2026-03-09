import Foundation
import Combine

@MainActor
class ExpenseFormViewModel: ObservableObject {
    // Form fields
    @Published var name = ""
    @Published var amountText = ""
    @Published var categoryId = "subscription"
    @Published var paymentDay = 1
    @Published var paymentMethodType: PaymentMethodType = .creditCard
    @Published var paymentMethodDetail = ""
    @Published var contractStartDate: Date?
    @Published var renewalDate: Date?
    @Published var cancellationNote = ""
    @Published var memo = ""
    @Published var iconName: String?

    // State
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSaved = false

    private let expenseService = ExpenseService.shared
    private let categoryService = CategoryService.shared
    private let authService = AuthService.shared

    private var editingExpense: Expense?

    var isEditing: Bool {
        editingExpense != nil
    }

    var categories: [Category] {
        categoryService.categories
    }

    var amount: Int {
        Int(amountText) ?? 0
    }

    var canSave: Bool {
        !name.isEmpty && amount > 0
    }

    // MARK: - Initialization

    func configure(with expense: Expense?) {
        guard let expense = expense else { return }

        editingExpense = expense
        name = expense.name
        amountText = String(expense.amount)
        categoryId = expense.categoryId
        paymentDay = expense.paymentDay
        paymentMethodType = expense.paymentMethod.type
        paymentMethodDetail = expense.paymentMethod.detail ?? ""
        contractStartDate = expense.contractStartDate
        renewalDate = expense.renewalDate
        cancellationNote = expense.cancellationNote ?? ""
        memo = expense.memo ?? ""
        iconName = expense.iconName
    }

    func selectService(_ service: ServiceInfo) {
        name = service.name
        categoryId = service.categoryId
        iconName = service.iconName
    }

    // MARK: - Save

    func save() async {
        guard let userId = authService.currentUser?.id else { return }
        guard canSave else { return }

        isLoading = true
        errorMessage = nil

        let paymentMethod = PaymentMethod(
            type: paymentMethodType,
            detail: paymentMethodDetail.isEmpty ? nil : paymentMethodDetail
        )

        do {
            if let existing = editingExpense {
                let updated = Expense(
                    id: existing.id,
                    userId: userId,
                    name: name,
                    amount: amount,
                    categoryId: categoryId,
                    paymentDay: paymentDay,
                    paymentMethod: paymentMethod,
                    contractStartDate: contractStartDate,
                    renewalDate: renewalDate,
                    cancellationNote: cancellationNote.isEmpty ? nil : cancellationNote,
                    memo: memo.isEmpty ? nil : memo,
                    iconName: iconName,
                    createdAt: existing.createdAt,
                    updatedAt: Date()
                )
                try await expenseService.updateExpense(updated)
            } else {
                let expense = Expense(
                    userId: userId,
                    name: name,
                    amount: amount,
                    categoryId: categoryId,
                    paymentDay: paymentDay,
                    paymentMethod: paymentMethod,
                    contractStartDate: contractStartDate,
                    renewalDate: renewalDate,
                    cancellationNote: cancellationNote.isEmpty ? nil : cancellationNote,
                    memo: memo.isEmpty ? nil : memo,
                    iconName: iconName
                )
                try await expenseService.addExpense(expense)
            }
            isSaved = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
