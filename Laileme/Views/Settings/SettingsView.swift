import SwiftUI

struct SettingsView: View {
    @ObservedObject var authService = AuthService.shared
    @Environment(\.dismiss) var dismiss

    @State private var showInviteCode = false
    @State private var showLeaveAlert = false
    @State private var showSignOutAlert = false

    @StateObject private var circleViewModel = CircleViewModel()

    var body: some View {
        NavigationView {
            List {
                // 个人信息
                Section("个人信息") {
                    HStack {
                        Text(authService.currentUser?.avatarEmoji ?? "🐱")
                            .font(.system(size: 40))

                        VStack(alignment: .leading) {
                            Text(authService.currentUser?.nickname ?? "用户")
                                .font(.headline)
                        }
                    }
                    .padding(.vertical, 8)
                }

                // 圈子信息
                if let circleId = authService.currentUser?.circleId {
                    Section("我的圈子") {
                        HStack {
                            Text("圈子名称")
                            Spacer()
                            Text(circleViewModel.circle?.name ?? "加载中...")
                                .foregroundColor(.secondary)
                        }

                        Button(action: { showInviteCode = true }) {
                            HStack {
                                Text("邀请码")
                                Spacer()
                                Text(circleViewModel.circle?.inviteCode ?? "...")
                                    .font(.system(.body, design: .monospaced))
                                    .foregroundColor(.pink)
                                Image(systemName: "doc.on.doc")
                                    .foregroundColor(.pink)
                            }
                        }

                        HStack {
                            Text("成员数")
                            Spacer()
                            Text("\(circleViewModel.members.count) 人")
                                .foregroundColor(.secondary)
                        }

                        Button(action: { showLeaveAlert = true }) {
                            Text("退出圈子")
                                .foregroundColor(.red)
                        }
                    }
                    .task {
                        try? await circleViewModel.loadCircle(circleId: circleId)
                    }
                }

                // 账号
                Section("账号") {
                    Button(action: { showSignOutAlert = true }) {
                        Text("退出登录")
                            .foregroundColor(.red)
                    }
                }

                // 关于
                Section("关于") {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
        .alert("邀请码", isPresented: $showInviteCode) {
            Button("复制") {
                UIPasteboard.general.string = circleViewModel.circle?.inviteCode ?? ""
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("邀请码：\(circleViewModel.circle?.inviteCode ?? "")\n\n分享给好友，让ta加入圈子吧！")
        }
        .alert("确定要退出圈子吗？", isPresented: $showLeaveAlert) {
            Button("退出", role: .destructive) {
                leaveCircle()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("退出后需要重新通过邀请码加入")
        }
        .alert("确定要退出登录吗？", isPresented: $showSignOutAlert) {
            Button("退出", role: .destructive) {
                authService.signOut()
                dismiss()
            }
            Button("取消", role: .cancel) {}
        }
    }

    private func leaveCircle() {
        guard let user = authService.currentUser else { return }

        Task {
            try? await circleViewModel.leaveCircle(user: user)
            var updatedUser = user
            updatedUser.circleId = nil
            try? await authService.updateUser(updatedUser)
            dismiss()
        }
    }
}

#Preview {
    SettingsView()
}
