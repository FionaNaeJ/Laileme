import Foundation

@MainActor
class CircleViewModel: ObservableObject {
    @Published var circle: Circle?
    @Published var members: [User] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let cloudKit = CloudKitService.shared

    func createCircle(name: String, creatorId: String) async throws -> Circle {
        isLoading = true
        defer { isLoading = false }

        let newCircle = Circle(name: name, createdBy: creatorId)
        try await cloudKit.saveCircle(newCircle)

        // 创建预设问题
        let presetQuestions = Question.presetQuestions(circleId: newCircle.id)
        try await cloudKit.saveQuestions(presetQuestions)

        self.circle = newCircle
        return newCircle
    }

    func joinCircle(inviteCode: String, user: User) async throws {
        isLoading = true
        defer { isLoading = false }

        guard let foundCircle = try await cloudKit.fetchCircle(byInviteCode: inviteCode.uppercased()) else {
            throw CircleError.invalidInviteCode
        }

        // 检查圈子人数
        let existingMembers = try await cloudKit.fetchUsers(inCircle: foundCircle.id)
        if existingMembers.count >= 10 {
            throw CircleError.circleFull
        }

        // 更新用户的圈子ID
        var updatedUser = user
        updatedUser.circleId = foundCircle.id
        try await cloudKit.updateUser(updatedUser)

        self.circle = foundCircle
        self.members = existingMembers + [updatedUser]
    }

    func loadCircle(circleId: String) async throws {
        isLoading = true
        defer { isLoading = false }

        circle = try await cloudKit.fetchCircle(byId: circleId)
        if let circleId = circle?.id {
            members = try await cloudKit.fetchUsers(inCircle: circleId)
        }
    }

    func leaveCircle(user: User) async throws {
        isLoading = true
        defer { isLoading = false }

        var updatedUser = user
        updatedUser.circleId = nil
        try await cloudKit.updateUser(updatedUser)

        circle = nil
        members = []
    }
}

enum CircleError: LocalizedError {
    case invalidInviteCode
    case circleFull

    var errorDescription: String? {
        switch self {
        case .invalidInviteCode:
            return "邀请码不存在，请检查后重试"
        case .circleFull:
            return "这个圈子已经满员啦（最多10人）"
        }
    }
}
