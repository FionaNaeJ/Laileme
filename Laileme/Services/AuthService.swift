import Foundation
import AuthenticationServices

class AuthService: NSObject, ObservableObject {
    static let shared = AuthService()

    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false

    private let userDefaultsKey = "currentUserId"

    override init() {
        super.init()
        checkExistingAuth()
    }

    private func checkExistingAuth() {
        // 检查是否有已保存的用户
        if let userId = UserDefaults.standard.string(forKey: userDefaultsKey) {
            Task {
                await loadUser(userId: userId)
            }
        }
    }

    private func loadUser(userId: String) async {
        do {
            if let user = try await CloudKitService.shared.fetchUser(byAppleUserId: userId) {
                await MainActor.run {
                    self.currentUser = user
                    self.isAuthenticated = true
                }
            }
        } catch {
            print("Failed to load user: \(error)")
        }
    }

    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws {
        await MainActor.run { isLoading = true }
        defer { Task { await MainActor.run { isLoading = false } } }

        let appleUserId = credential.user

        // 检查用户是否已存在
        if let existingUser = try await CloudKitService.shared.fetchUser(byAppleUserId: appleUserId) {
            await MainActor.run {
                self.currentUser = existingUser
                self.isAuthenticated = true
            }
            UserDefaults.standard.set(appleUserId, forKey: userDefaultsKey)
            return
        }

        // 创建新用户
        let nickname: String
        if let fullName = credential.fullName,
           let givenName = fullName.givenName {
            nickname = givenName
        } else {
            nickname = "用户\(String(appleUserId.prefix(4)))"
        }

        let newUser = User(
            appleUserId: appleUserId,
            nickname: nickname,
            avatarEmoji: ["🐱", "🐶", "🐰", "🐻", "🐼", "🦊", "🐨", "🐯"].randomElement()!
        )

        try await CloudKitService.shared.saveUser(newUser)

        await MainActor.run {
            self.currentUser = newUser
            self.isAuthenticated = true
        }
        UserDefaults.standard.set(appleUserId, forKey: userDefaultsKey)
    }

    func signOut() {
        currentUser = nil
        isAuthenticated = false
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
    }

    func updateUser(_ user: User) async throws {
        try await CloudKitService.shared.updateUser(user)
        await MainActor.run {
            self.currentUser = user
        }
    }
}
