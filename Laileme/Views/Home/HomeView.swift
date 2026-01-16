import SwiftUI

struct HomeView: View {
    @ObservedObject var authService = AuthService.shared
    @StateObject private var viewModel = HomeViewModel()

    @State private var showSettings = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 日期
                    Text("📅 \(viewModel.todayDisplayString)")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.top, 8)

                    if viewModel.isLoading {
                        ProgressView()
                            .padding(.top, 40)
                    } else {
                        // 问题列表
                        ForEach(viewModel.questions) { question in
                            QuestionCard(
                                question: question,
                                members: viewModel.members,
                                viewModel: viewModel,
                                currentUserId: authService.currentUser?.id ?? ""
                            )
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(viewModel.circle?.name ?? "来了么")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .refreshable {
                if let circleId = authService.currentUser?.circleId {
                    await viewModel.loadData(circleId: circleId)
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .task {
            if let circleId = authService.currentUser?.circleId {
                await viewModel.loadData(circleId: circleId)
            }
        }
    }
}

// MARK: - 问题卡片
struct QuestionCard: View {
    let question: Question
    let members: [User]
    @ObservedObject var viewModel: HomeViewModel
    let currentUserId: String

    var myAnswer: String? {
        viewModel.getUserAnswer(questionId: question.id, userId: currentUserId)
    }

    var body: some View {
        VStack(spacing: 16) {
            // 问题标题
            Text(question.text)
                .font(.title2)
                .fontWeight(.bold)

            // 选项按钮（如果我还没回答）
            if myAnswer == nil && !viewModel.userNotComing(userId: currentUserId) {
                HStack(spacing: 12) {
                    ForEach(question.options, id: \.self) { option in
                        OptionButton(option: option) {
                            Task {
                                await viewModel.submitAnswer(
                                    questionId: question.id,
                                    userId: currentUserId,
                                    answer: option
                                )
                            }
                        }
                    }
                }
            } else if let answer = myAnswer {
                // 已回答，显示我的答案（可点击修改）
                HStack(spacing: 12) {
                    ForEach(question.options, id: \.self) { option in
                        OptionButton(
                            option: option,
                            isSelected: option == answer
                        ) {
                            Task {
                                await viewModel.submitAnswer(
                                    questionId: question.id,
                                    userId: currentUserId,
                                    answer: option
                                )
                            }
                        }
                    }
                }
            }

            // 成员状态
            HStack(spacing: 16) {
                ForEach(members) { member in
                    MemberStatus(
                        member: member,
                        answer: viewModel.getUserAnswer(questionId: question.id, userId: member.id),
                        notComing: viewModel.userNotComing(userId: member.id) && question.order > 0
                    )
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

// MARK: - 选项按钮
struct OptionButton: View {
    let option: String
    var isSelected: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(option)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .pink)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(isSelected ? Color.pink : Color.pink.opacity(0.1))
                .cornerRadius(20)
        }
    }
}

// MARK: - 成员状态
struct MemberStatus: View {
    let member: User
    let answer: String?
    let notComing: Bool

    var statusText: String {
        if notComing {
            return "--"
        } else if let answer = answer {
            return answer
        } else {
            return "?"
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(member.avatarEmoji)
                .font(.title)

            Text(statusText)
                .font(.caption)
                .foregroundColor(answer != nil ? .primary : .secondary)

            Text(member.nickname)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    HomeView()
}
