import SwiftUI

struct ExpenseListView: View {
    @StateObject private var viewModel = ExpenseListViewModel()
    @State private var showingAddExpense = false
    @State private var selectedExpense: Expense?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category Filter
                CategoryFilterBar(
                    categories: viewModel.categories,
                    selectedId: viewModel.selectedCategoryId,
                    onSelect: { viewModel.selectCategory($0) }
                )

                // Expense List
                if viewModel.filteredExpenses.isEmpty {
                    emptyView
                } else {
                    List {
                        ForEach(viewModel.filteredExpenses) { expense in
                            ExpenseRowView(
                                expense: expense,
                                category: viewModel.categories.first { $0.id == expense.categoryId }
                            )
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedExpense = expense
                            }
                        }
                        .onDelete { indexSet in
                            Task {
                                for index in indexSet {
                                    let expense = viewModel.filteredExpenses[index]
                                    await viewModel.deleteExpense(expense)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("支出一覧")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddExpense = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddExpense) {
                ExpenseFormView()
            }
            .sheet(item: $selectedExpense) { expense in
                ExpenseFormView(expense: expense)
            }
            .refreshable {
                await viewModel.loadData()
            }
            .task {
                await viewModel.loadData()
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "tray")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("支出がありません")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("右上の + ボタンから追加してください")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
            Spacer()
        }
    }
}

struct CategoryFilterBar: View {
    let categories: [Category]
    let selectedId: String?
    let onSelect: (String?) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(
                    title: "すべて",
                    isSelected: selectedId == nil,
                    color: Theme.primary
                ) {
                    onSelect(nil)
                }

                ForEach(categories) { category in
                    FilterChip(
                        title: category.name,
                        isSelected: selectedId == category.id,
                        color: category.color
                    ) {
                        onSelect(category.id)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color(UIColor.systemBackground))
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundStyle(isSelected ? .white : color)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? color : color.opacity(0.1))
                .cornerRadius(20)
        }
    }
}

#Preview {
    ExpenseListView()
}
