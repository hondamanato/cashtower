import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Monthly Total Card
                    MonthlyTotalCard(amount: viewModel.totalAmount)

                    // Upcoming Payments
                    UpcomingPaymentsCard(expenses: viewModel.upcomingExpenses)
                }
                .padding()
            }
            .navigationTitle("ホーム")
            .refreshable {
                await viewModel.loadData()
            }
            .task {
                await viewModel.loadData()
            }
            .overlay {
                if viewModel.isLoading && viewModel.totalAmount == 0 {
                    ProgressView()
                }
            }
        }
    }
}

#Preview {
    HomeView()
}
