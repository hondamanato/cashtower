import SwiftUI

struct ExpenseFormView: View {
    @StateObject private var viewModel = ExpenseFormViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showingServiceSearch = false

    let expense: Expense?

    init(expense: Expense? = nil) {
        self.expense = expense
    }

    var body: some View {
        NavigationStack {
            Form {
                // Service Search Section
                Section {
                    Button {
                        showingServiceSearch = true
                    } label: {
                        HStack {
                            Image(systemName: "magnifyingglass")
                            Text("サービスを検索")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Basic Info
                Section("基本情報") {
                    TextField("名前", text: $viewModel.name)

                    HStack {
                        Text("¥")
                            .foregroundStyle(.secondary)
                        TextField("金額", text: $viewModel.amountText)
                            .keyboardType(.numberPad)
                    }

                    Picker("カテゴリ", selection: $viewModel.categoryId) {
                        ForEach(viewModel.categories) { category in
                            Label(category.name, systemImage: category.iconName)
                                .tag(category.id)
                        }
                    }

                    Picker("支払日", selection: $viewModel.paymentDay) {
                        ForEach(1...31, id: \.self) { day in
                            Text("\(day)日").tag(day)
                        }
                    }
                }

                // Payment Method
                Section("支払方法") {
                    Picker("種別", selection: $viewModel.paymentMethodType) {
                        ForEach(PaymentMethodType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.iconName)
                                .tag(type)
                        }
                    }

                    TextField("カード名・口座情報（任意）", text: $viewModel.paymentMethodDetail)
                }

                // Contract Info
                Section("契約情報（任意）") {
                    DatePicker(
                        "契約開始日",
                        selection: Binding(
                            get: { viewModel.contractStartDate ?? Date() },
                            set: { viewModel.contractStartDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    DatePicker(
                        "更新日",
                        selection: Binding(
                            get: { viewModel.renewalDate ?? Date() },
                            set: { viewModel.renewalDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    TextField("解約方法メモ", text: $viewModel.cancellationNote, axis: .vertical)
                        .lineLimit(2...4)
                }

                // Memo
                Section("メモ（任意）") {
                    TextField("自由記述", text: $viewModel.memo, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(viewModel.isEditing ? "支出を編集" : "支出を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        Task {
                            await viewModel.save()
                            if viewModel.isSaved {
                                dismiss()
                            }
                        }
                    }
                    .disabled(!viewModel.canSave || viewModel.isLoading)
                }
            }
            .sheet(isPresented: $showingServiceSearch) {
                ServiceSearchView { service in
                    viewModel.selectService(service)
                }
            }
            .onAppear {
                viewModel.configure(with: expense)
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView()
                }
            }
        }
    }
}

#Preview {
    ExpenseFormView()
}
