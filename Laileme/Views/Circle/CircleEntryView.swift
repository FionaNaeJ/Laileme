import SwiftUI

struct CircleEntryView: View {
    @ObservedObject var authService = AuthService.shared
    @StateObject private var viewModel = CircleViewModel()

    @State private var showCreateSheet = false
    @State private var showJoinSheet = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // 欢迎语
            VStack(spacing: 12) {
                Text("👋")
                    .font(.system(size: 60))

                Text("Hi, \(authService.currentUser?.nickname ?? "朋友")")
                    .font(.title)
                    .fontWeight(.bold)

                Text("你还没有加入圈子\n创建一个或者加入好友的圈子吧")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            // 按钮区
            VStack(spacing: 16) {
                Button(action: { showCreateSheet = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("创建新圈子")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.pink)
                    .cornerRadius(27)
                }

                Button(action: { showJoinSheet = true }) {
                    HStack {
                        Image(systemName: "person.badge.plus")
                        Text("加入好友的圈子")
                    }
                    .font(.headline)
                    .foregroundColor(.pink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.pink.opacity(0.1))
                    .cornerRadius(27)
                }
            }
            .padding(.horizontal, 24)

            Spacer()
                .frame(height: 40)
        }
        .sheet(isPresented: $showCreateSheet) {
            CreateCircleSheet(viewModel: viewModel)
        }
        .sheet(isPresented: $showJoinSheet) {
            JoinCircleSheet(viewModel: viewModel)
        }
    }
}

// MARK: - 创建圈子 Sheet
struct CreateCircleSheet: View {
    @ObservedObject var viewModel: CircleViewModel
    @ObservedObject var authService = AuthService.shared
    @Environment(\.dismiss) var dismiss

    @State private var circleName = ""
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("给圈子起个名字")
                        .font(.headline)

                    TextField("比如：摸鱼小分队", text: $circleName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .font(.body)
                }
                .padding(.top, 20)

                Spacer()

                Button(action: createCircle) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("创建圈子")
                    }
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(circleName.isEmpty ? Color.gray : Color.pink)
                .cornerRadius(27)
                .disabled(circleName.isEmpty || viewModel.isLoading)
            }
            .padding()
            .navigationTitle("创建圈子")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
        }
        .alert("创建失败", isPresented: $showError) {
            Button("好的", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private func createCircle() {
        guard let user = authService.currentUser else { return }

        Task {
            do {
                let newCircle = try await viewModel.createCircle(name: circleName, creatorId: user.id)

                // 更新用户的圈子ID
                var updatedUser = user
                updatedUser.circleId = newCircle.id
                try await authService.updateUser(updatedUser)

                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
}

// MARK: - 加入圈子 Sheet
struct JoinCircleSheet: View {
    @ObservedObject var viewModel: CircleViewModel
    @ObservedObject var authService = AuthService.shared
    @Environment(\.dismiss) var dismiss

    @State private var inviteCode = ""
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("输入邀请码")
                        .font(.headline)

                    TextField("6位邀请码", text: $inviteCode)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .font(.system(size: 24, weight: .medium, design: .monospaced))
                        .multilineTextAlignment(.center)
                        .textInputAutocapitalization(.characters)
                        .onChange(of: inviteCode) { oldValue, newValue in
                            inviteCode = String(newValue.prefix(6)).uppercased()
                        }
                }
                .padding(.top, 20)

                Spacer()

                Button(action: joinCircle) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("加入圈子")
                    }
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(inviteCode.count == 6 ? Color.pink : Color.gray)
                .cornerRadius(27)
                .disabled(inviteCode.count != 6 || viewModel.isLoading)
            }
            .padding()
            .navigationTitle("加入圈子")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
        }
        .alert("加入失败", isPresented: $showError) {
            Button("好的", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private func joinCircle() {
        guard let user = authService.currentUser else { return }

        Task {
            do {
                try await viewModel.joinCircle(inviteCode: inviteCode, user: user)

                // 重新加载用户信息
                var updatedUser = user
                updatedUser.circleId = viewModel.circle?.id
                try await authService.updateUser(updatedUser)

                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
}

#Preview {
    CircleEntryView()
}
