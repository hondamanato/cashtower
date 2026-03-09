import Foundation
import Combine

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var errorMessage: String?

    private let authService = AuthService.shared

    var currentUser: AppUser? {
        authService.currentUser
    }

    var displayName: String {
        currentUser?.displayName ?? currentUser?.email ?? "ユーザー"
    }

    var email: String {
        currentUser?.email ?? ""
    }

    func signOut() {
        do {
            try authService.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
