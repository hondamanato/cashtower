import SwiftUI

struct ServiceSearchView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    let onSelect: (ServiceInfo) -> Void

    var filteredServices: [ServiceInfo] {
        ServiceData.search(searchText)
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredServices) { service in
                    Button {
                        onSelect(service)
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: service.iconName)
                                .font(.title2)
                                .foregroundStyle(Theme.primary)
                                .frame(width: 40)

                            Text(service.name)
                                .foregroundStyle(Theme.textPrimary)

                            Spacer()
                        }
                        .contentShape(Rectangle())
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("サービスを検索")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "サービス名を入力")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ServiceSearchView { service in
        print("Selected: \(service.name)")
    }
}
