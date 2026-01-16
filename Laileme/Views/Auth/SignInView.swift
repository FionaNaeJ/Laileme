import SwiftUI
import AuthenticationServices

struct SignInView: View {
    @ObservedObject var authService = AuthService.shared
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            // Logo 和标题
            VStack(spacing: 16) {
                Text("🙋")
                    .font(.system(size: 80))

                Text("来了么")
                    .font(.system(size: 42, weight: .bold))

                Text("和好友们的每日小默契")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // 登录按钮
            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName]
            } onCompletion: { result in
                handleSignIn(result: result)
            }
            .signInWithAppleButtonStyle(.black)
            .frame(height: 54)
            .frame(maxWidth: 280)
            .cornerRadius(27)

            Spacer()
                .frame(height: 60)
        }
        .padding()
        .alert("登录失败", isPresented: $showError) {
            Button("好的", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private func handleSignIn(result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                Task {
                    do {
                        try await authService.signInWithApple(credential: credential)
                    } catch {
                        await MainActor.run {
                            errorMessage = error.localizedDescription
                            showError = true
                        }
                    }
                }
            }
        case .failure(let error):
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

#Preview {
    SignInView()
}
