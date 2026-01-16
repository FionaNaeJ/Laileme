import Foundation

@MainActor
class HomeViewModel: ObservableObject {
    @Published var circle: Circle?
    @Published var members: [User] = []
    @Published var questions: [Question] = []
    @Published var todayAnswers: [Answer] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let cloudKit = CloudKitService.shared

    var todayString: String {
        Answer.todayString()
    }

    var todayDisplayString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 EEEE"
        return formatter.string(from: Date())
    }

    func loadData(circleId: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            // 并行加载数据
            async let circleTask = cloudKit.fetchCircle(byId: circleId)
            async let membersTask = cloudKit.fetchUsers(inCircle: circleId)
            async let questionsTask = cloudKit.fetchQuestions(inCircle: circleId)

            circle = try await circleTask
            members = try await membersTask
            questions = try await questionsTask

            // 加载今日回答
            todayAnswers = try await cloudKit.fetchAnswers(
                forDate: todayString,
                inCircle: circleId,
                questions: questions
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func submitAnswer(questionId: String, userId: String, answer: String) async {
        // 检查是否已有回答
        if let existingAnswer = todayAnswers.first(where: {
            $0.questionId == questionId && $0.userId == userId
        }) {
            // 更新已有回答
            var updatedAnswer = existingAnswer
            updatedAnswer.answer = answer
            updatedAnswer.answeredAt = Date()

            do {
                try await cloudKit.updateAnswer(updatedAnswer)
                if let index = todayAnswers.firstIndex(where: { $0.id == existingAnswer.id }) {
                    todayAnswers[index] = updatedAnswer
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        } else {
            // 创建新回答
            let newAnswer = Answer(
                questionId: questionId,
                userId: userId,
                answer: answer
            )

            do {
                try await cloudKit.saveAnswer(newAnswer)
                todayAnswers.append(newAnswer)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func getAnswer(questionId: String, userId: String) -> Answer? {
        todayAnswers.first { $0.questionId == questionId && $0.userId == userId }
    }

    func getUserAnswer(questionId: String, userId: String) -> String? {
        getAnswer(questionId: questionId, userId: userId)?.answer
    }

    // 判断用户是否选了"不来"（不来噜），用于跳过后续问题
    func userNotComing(userId: String) -> Bool {
        guard let firstQuestion = questions.first else { return false }
        let answer = getUserAnswer(questionId: firstQuestion.id, userId: userId)
        return answer == "不来噜"
    }
}
