import Foundation

enum PaymentMethodType: String, Codable, CaseIterable {
    case creditCard = "credit_card"
    case bankTransfer = "bank_transfer"
    case other = "other"

    var displayName: String {
        switch self {
        case .creditCard: return "クレジットカード"
        case .bankTransfer: return "口座振替"
        case .other: return "その他"
        }
    }

    var iconName: String {
        switch self {
        case .creditCard: return "creditcard"
        case .bankTransfer: return "building.columns"
        case .other: return "questionmark.circle"
        }
    }
}

struct PaymentMethod: Codable, Hashable {
    var type: PaymentMethodType
    var detail: String?

    init(type: PaymentMethodType = .creditCard, detail: String? = nil) {
        self.type = type
        self.detail = detail
    }
}
