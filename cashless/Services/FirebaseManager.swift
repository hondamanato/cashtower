import Foundation
import FirebaseCore

class FirebaseManager {
    static let shared = FirebaseManager()

    private init() {}

    func configure() {
        FirebaseApp.configure()
    }
}
