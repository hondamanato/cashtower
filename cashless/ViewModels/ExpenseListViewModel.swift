import Foundation
import Combine

@MainActor
class ExpenseListViewModel: ObservableObject {
    @Published var expenses: [Expense] = []
    @Published var selectedCategoryId: String?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let expenseService = ExpenseService.shared
    private let authService = AuthService.shared
    private let categoryService = CategoryService.shared
    private var cancellables = Set<AnyCancellable>()

    var currentUserId: String? {
        authService.currentUser?.id
    }

    var categories: [Category] {
        categoryService.categories
    }

    var filteredExpenses: [Expense] {
        guard let userId = currentUserId else { return [] }

        var result = expenses.filter { $0.userId == userId }

        if let categoryId = selectedCategoryId {
            result = result.filter { $0.categoryId == categoryId }
        }

        return result.sorted { $0.paymentDay < $1.paymentDay }
    }

    init() {
        expenseService.$expenses
            .receive(on: DispatchQueue.main)
            .sink { [weak self] expenses in
                self?.expenses = expenses
            }
            .store(in: &cancellables)
    }

    func loadData() async {
        guard let userId = currentUserId else { return }

        isLoading = true
        errorMessage = nil

        expenseService.startListening(for: userId)
        expenses = expenseService.expenses

        isLoading = false
    }

    func deleteExpense(_ expense: Expense) async {
        do {
            try await expenseService.deleteExpense(expense)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func selectCategory(_ categoryId: String?) {
        selectedCategoryId = categoryId
    }
}
