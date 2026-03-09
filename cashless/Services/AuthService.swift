import Foundation
import AuthenticationServices
import FirebaseAuth
import FirebaseFirestore
import Combine

enum AuthError: LocalizedError {
    case signInFailed
    case signUpFailed
    case signOutFailed
    case userNotFound
    case invalidCredentials
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .signInFailed: return "サインインに失敗しました"
        case .signUpFailed: return "アカウント作成に失敗しました"
        case .signOutFailed: return "サインアウトに失敗しました"
        case .userNotFound: return "ユーザーが見つかりません"
        case .invalidCredentials: return "メールアドレスまたはパスワードが正しくありません"
        case .unknown(let message): return message
        }
    }
}

@MainActor
class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var currentUser: AppUser?
    @Published var isAuthenticated = false

    private var authStateListener: AuthStateDidChangeListenerHandle?
    private let db = Firestore.firestore()

    private init() {
        setupAuthStateListener()
    }

    deinit {
        if let listener = authStateListener {
            Auth.auth().removeStateDidChangeListener(listener)
        }
    }

    private func setupAuthStateListener() {
        authStateListener = Auth.auth().addStateDidChangeListener { [weak self] _, firebaseUser in
            Task { @MainActor in
                if let firebaseUser = firebaseUser {
                    await self?.fetchOrCreateUser(firebaseUser: firebaseUser)
                } else {
                    self?.currentUser = nil
                    self?.isAuthenticated = false
                }
            }
        }
    }

    private func fetchOrCreateUser(firebaseUser: FirebaseAuth.User) async {
        let userRef = db.collection("users").document(firebaseUser.uid)

        do {
            let document = try await userRef.getDocument()
            if document.exists, let data = document.data() {
                self.currentUser = AppUser(
                    id: firebaseUser.uid,
                    email: data["email"] as? String,
                    displayName: data["displayName"] as? String,
                    createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date(),
                    updatedAt: (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
                )
            } else {
                let newUser = AppUser(
                    id: firebaseUser.uid,
                    email: firebaseUser.email,
                    displayName: firebaseUser.displayName,
                    createdAt: Date(),
                    updatedAt: Date()
                )
                try await saveUserToFirestore(newUser)
                self.currentUser = newUser
            }
            self.isAuthenticated = true
        } catch {
            print("Error fetching user: \(error)")
            self.currentUser = AppUser(
                id: firebaseUser.uid,
                email: firebaseUser.email,
                displayName: firebaseUser.displayName
            )
            self.isAuthenticated = true
        }
    }

    private func saveUserToFirestore(_ user: AppUser) async throws {
        let userRef = db.collection("users").document(user.id)
        let data: [String: Any] = [
            "email": user.email ?? "",
            "displayName": user.displayName ?? "",
            "createdAt": Timestamp(date: user.createdAt),
            "updatedAt": Timestamp(date: user.updatedAt)
        ]
        try await userRef.setData(data)
    }

    // MARK: - Email/Password Authentication

    func signIn(email: String, password: String) async throws {
        do {
            try await Auth.auth().signIn(withEmail: email, password: password)
        } catch let error as NSError {
            if error.code == AuthErrorCode.wrongPassword.rawValue ||
               error.code == AuthErrorCode.userNotFound.rawValue {
                throw AuthError.invalidCredentials
            }
            throw AuthError.signInFailed
        }
    }

    func signUp(email: String, password: String) async throws {
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let newUser = AppUser(
                id: result.user.uid,
                email: email,
                createdAt: Date(),
                updatedAt: Date()
            )
            try await saveUserToFirestore(newUser)
        } catch {
            throw AuthError.signUpFailed
        }
    }

    // MARK: - Apple Sign In

    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws {
        guard let identityToken = credential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8) else {
            throw AuthError.signInFailed
        }

        let firebaseCredential = OAuthProvider.appleCredential(
            withIDToken: tokenString,
            rawNonce: nil,
            fullName: credential.fullName
        )

        do {
            let result = try await Auth.auth().signIn(with: firebaseCredential)

            let displayName = [credential.fullName?.givenName, credential.fullName?.familyName]
                .compactMap { $0 }
                .joined(separator: " ")

            if !displayName.isEmpty {
                let changeRequest = result.user.createProfileChangeRequest()
                changeRequest.displayName = displayName
                try? await changeRequest.commitChanges()
            }
        } catch {
            throw AuthError.signInFailed
        }
    }

    // MARK: - Sign Out

    func signOut() throws {
        do {
            try Auth.auth().signOut()
        } catch {
            throw AuthError.signOutFailed
        }
    }
}
