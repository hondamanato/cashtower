import Foundation

struct AppUser: Identifiable, Codable {
    var id: String
    var email: String?
    var displayName: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String,
        email: String? = nil,
        displayName: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
