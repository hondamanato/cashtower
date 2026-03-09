import SwiftUI

struct Category: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var iconName: String
    var colorIndex: Int
    var isCustom: Bool
    var order: Int

    var color: Color {
        Theme.categoryColors[colorIndex % Theme.categoryColors.count]
    }

    static let defaultCategories: [Category] = [
        Category(id: "subscription", name: "サブスクリプション", iconName: "play.circle", colorIndex: 0, isCustom: false, order: 0),
        Category(id: "utilities", name: "光熱費", iconName: "bolt.circle", colorIndex: 1, isCustom: false, order: 1),
        Category(id: "communication", name: "通信費", iconName: "antenna.radiowaves.left.and.right.circle", colorIndex: 2, isCustom: false, order: 2),
        Category(id: "housing", name: "住居費", iconName: "house.circle", colorIndex: 3, isCustom: false, order: 3),
        Category(id: "insurance", name: "保険", iconName: "shield.checkered", colorIndex: 4, isCustom: false, order: 4),
        Category(id: "other", name: "その他", iconName: "ellipsis.circle", colorIndex: 5, isCustom: false, order: 5),
    ]
}
