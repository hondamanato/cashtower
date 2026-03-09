import Foundation
import Combine

@MainActor
class CategoryService: ObservableObject {
    static let shared = CategoryService()

    @Published var categories: [Category] = []

    private let userDefaultsKey = "customCategories"

    private init() {
        loadCategories()
    }

    private func loadCategories() {
        var allCategories = Category.defaultCategories

        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let customCategories = try? JSONDecoder().decode([Category].self, from: data) {
            allCategories.append(contentsOf: customCategories)
        }

        self.categories = allCategories.sorted { $0.order < $1.order }
    }

    private func saveCustomCategories() {
        let customCategories = categories.filter { $0.isCustom }
        if let encoded = try? JSONEncoder().encode(customCategories) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }

    // MARK: - Operations

    func addCategory(_ category: Category) {
        var newCategory = category
        newCategory.isCustom = true
        newCategory.order = categories.count
        categories.append(newCategory)
        saveCustomCategories()
    }

    func updateCategory(_ category: Category) {
        if let index = categories.firstIndex(where: { $0.id == category.id }) {
            categories[index] = category
            saveCustomCategories()
        }
    }

    func deleteCategory(_ category: Category) {
        guard category.isCustom else { return }
        categories.removeAll { $0.id == category.id }
        saveCustomCategories()
    }

    func category(for id: String) -> Category? {
        categories.first { $0.id == id }
    }
}
