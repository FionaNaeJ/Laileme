//
//  ContentView.swift
//  Laileme
//
//  Created by ByteDance on 2026/1/16.
//

import SwiftUI

struct ContentView: View {
    var authService = AuthService.shared

    // 开发模式：设为 true 可以跳过登录直接预览界面
    let devMode = true
    // 预览哪个界面：signIn, circleEntry, home
    let devPreview = "circleEntry"

    var body: some View {
        Group {
            if devMode {
                // 开发模式：直接显示指定界面
                switch devPreview {
                case "signIn":
                    SignInView()
                case "circleEntry":
                    CircleEntryPreview()
                case "home":
                    HomeViewPreview()
                default:
                    SignInView()
                }
            } else if authService.isLoading {
                // 启动加载
                LaunchView()
            } else if !authService.isAuthenticated {
                // 未登录
                SignInView()
            } else if authService.currentUser?.circleId == nil {
                // 已登录但未加入圈子
                CircleEntryView()
            } else {
                // 已登录且已加入圈子
                HomeView()
            }
        }
    }
}

// MARK: - 预览用的主界面（带假数据）
struct HomeViewPreview: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("📅 1月16日 星期四")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.top, 8)

                    // 问题卡片1
                    PreviewQuestionCard(
                        question: "来上班不？",
                        options: ["来嘟", "不来噜", "晚点到喔"],
                        members: [
                            ("🐱", "小猫", "来嘟"),
                            ("🐶", "小狗", "来嘟"),
                            ("🐰", "小兔", "?"),
                            ("🐻", "小熊", "晚点到喔")
                        ]
                    )

                    // 问题卡片2
                    PreviewQuestionCard(
                        question: "出门了咩？",
                        options: ["出了鸭", "还没嘞", "快了快了"],
                        members: [
                            ("🐱", "小猫", "出了鸭"),
                            ("🐶", "小狗", "?"),
                            ("🐰", "小兔", "?"),
                            ("🐻", "小熊", "还没嘞")
                        ]
                    )

                    // 问题卡片3
                    PreviewQuestionCard(
                        question: "吃食堂不？",
                        options: ["吃嘟", "不吃噜", "晚点到喔"],
                        members: [
                            ("🐱", "小猫", "?"),
                            ("🐶", "小狗", "?"),
                            ("🐰", "小兔", "?"),
                            ("🐻", "小熊", "?")
                        ]
                    )
                }
                .padding()
            }
            .navigationTitle("摸鱼小分队")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "gearshape")
                    }
                }
            }
        }
    }
}

// 预览用的问题卡片
struct PreviewQuestionCard: View {
    let question: String
    let options: [String]
    let members: [(String, String, String)] // emoji, name, answer

    var body: some View {
        VStack(spacing: 16) {
            Text(question)
                .font(.title2)
                .fontWeight(.bold)

            // 选项按钮
            HStack(spacing: 12) {
                ForEach(options, id: \.self) { option in
                    Button(action: {}) {
                        Text(option)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.pink)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.pink.opacity(0.1))
                            .cornerRadius(20)
                    }
                }
            }

            // 成员状态
            HStack(spacing: 16) {
                ForEach(members, id: \.1) { member in
                    VStack(spacing: 4) {
                        Text(member.0)
                            .font(.title)
                        Text(member.2)
                            .font(.caption)
                            .foregroundColor(member.2 != "?" ? .primary : .secondary)
                        Text(member.1)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.top, 8)
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, y: 2)
    }
}

// MARK: - 预览用的加入圈子界面
struct CircleEntryPreview: View {
    @State private var showCreateSheet = false
    @State private var showJoinSheet = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // 欢迎语
            VStack(spacing: 12) {
                Text("👋")
                    .font(.system(size: 60))

                Text("Hi, 小猫咪")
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
            CreateCirclePreviewSheet()
        }
        .sheet(isPresented: $showJoinSheet) {
            JoinCirclePreviewSheet()
        }
    }
}

// 预览用的创建圈子弹窗
struct CreateCirclePreviewSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var circleName = ""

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

                Button(action: { dismiss() }) {
                    Text("创建圈子")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(circleName.isEmpty ? Color.gray : Color.pink)
                .cornerRadius(27)
                .disabled(circleName.isEmpty)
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
    }
}

// 预览用的加入圈子弹窗
struct JoinCirclePreviewSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var inviteCode = ""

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
                }
                .padding(.top, 20)

                Spacer()

                Button(action: { dismiss() }) {
                    Text("加入圈子")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(inviteCode.count == 6 ? Color.pink : Color.gray)
                .cornerRadius(27)
                .disabled(inviteCode.count != 6)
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
    }
}

struct LaunchView: View {
    var body: some View {
        VStack {
            Text("🙋")
                .font(.system(size: 60))
            ProgressView()
                .padding(.top, 20)
        }
    }
}

#Preview {
    ContentView()
}
