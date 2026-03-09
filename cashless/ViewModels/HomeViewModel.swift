import Foundation
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    @Published var totalAmount: Int = 0
    @Published var upcomingExpenses: [Expense] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let expenseService = ExpenseService.shared
    private let authService = AuthService.shared
    private var cancellables = Set<AnyCancellable>()

    var currentUserId: String? {
        authService.currentUser?.id
    }

    init() {
        expenseService.$expenses
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateComputedValues()
            }
            .store(in: &cancellables)
    }

    private func updateComputedValues() {
        guard let userId = currentUserId else { return }
        totalAmount = expenseService.totalAmount(for: userId)
        upcomingExpenses = expenseService.upcomingExpenses(for: userId, days: 7)
    }

    func loadData() async {
        guard let userId = currentUserId else { return }

        isLoading = true
        errorMessage = nil

        expenseService.startListening(for: userId)
        updateComputedValues()

        isLoading = false
    }
}
