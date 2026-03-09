import Foundation
import AuthenticationServices
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let authService = AuthService.shared

    var isAuthenticated: Bool {
        authService.isAuthenticated
    }

    var currentUser: AppUser? {
        authService.currentUser
    }

    // MARK: - Validation

    var isEmailValid: Bool {
        email.contains("@") && email.contains(".")
    }

    var isPasswordValid: Bool {
        password.count >= 6
    }

    var doPasswordsMatch: Bool {
        password == confirmPassword
    }

    var canSignIn: Bool {
        isEmailValid && isPasswordValid
    }

    var canSignUp: Bool {
        isEmailValid && isPasswordValid && doPasswordsMatch
    }

    // MARK: - Actions

    func signIn() async {
        guard canSignIn else { return }

        isLoading = true
        errorMessage = nil

        do {
            try await authService.signIn(email: email, password: password)
            clearFields()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func signUp() async {
        guard canSignUp else { return }

        isLoading = true
        errorMessage = nil

        do {
            try await authService.signUp(email: email, password: password)
            clearFields()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async {
        isLoading = true
        errorMessage = nil

        do {
            try await authService.signInWithApple(credential: credential)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func signOut() {
        do {
            try authService.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func clearFields() {
        email = ""
        password = ""
        confirmPassword = ""
    }
}
