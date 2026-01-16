import Foundation
import CloudKit

class CloudKitService {
    static let shared = CloudKitService()

    private let container: CKContainer
    private let publicDB: CKDatabase

    private init() {
        // TODO: 替换为你的 CloudKit 容器 ID
        container = CKContainer.default()
        publicDB = container.publicCloudDatabase
    }

    // MARK: - User

    func saveUser(_ user: User) async throws {
        let record = user.toRecord()
        try await publicDB.save(record)
    }

    func fetchUser(byAppleUserId appleUserId: String) async throws -> User? {
        let predicate = NSPredicate(format: "appleUserId == %@", appleUserId)
        let query = CKQuery(recordType: User.recordType, predicate: predicate)

        let (results, _) = try await publicDB.records(matching: query)

        for (_, result) in results {
            if case .success(let record) = result {
                return User(record: record)
            }
        }
        return nil
    }

    func fetchUsers(inCircle circleId: String) async throws -> [User] {
        let predicate = NSPredicate(format: "circleId == %@", circleId)
        let query = CKQuery(recordType: User.recordType, predicate: predicate)

        let (results, _) = try await publicDB.records(matching: query)

        var users: [User] = []
        for (_, result) in results {
            if case .success(let record) = result,
               let user = User(record: record) {
                users.append(user)
            }
        }
        return users
    }

    func updateUser(_ user: User) async throws {
        let recordID = CKRecord.ID(recordName: user.id)
        let record = try await publicDB.record(for: recordID)
        record["nickname"] = user.nickname
        record["avatarEmoji"] = user.avatarEmoji
        record["circleId"] = user.circleId
        try await publicDB.save(record)
    }

    // MARK: - Circle

    func saveCircle(_ circle: Circle) async throws {
        let record = circle.toRecord()
        try await publicDB.save(record)
    }

    func fetchCircle(byInviteCode code: String) async throws -> Circle? {
        let predicate = NSPredicate(format: "inviteCode == %@", code)
        let query = CKQuery(recordType: Circle.recordType, predicate: predicate)

        let (results, _) = try await publicDB.records(matching: query)

        for (_, result) in results {
            if case .success(let record) = result {
                return Circle(record: record)
            }
        }
        return nil
    }

    func fetchCircle(byId id: String) async throws -> Circle? {
        let recordID = CKRecord.ID(recordName: id)
        let record = try await publicDB.record(for: recordID)
        return Circle(record: record)
    }

    // MARK: - Question

    func saveQuestions(_ questions: [Question]) async throws {
        for question in questions {
            let record = question.toRecord()
            try await publicDB.save(record)
        }
    }

    func fetchQuestions(inCircle circleId: String) async throws -> [Question] {
        let predicate = NSPredicate(format: "circleId == %@", circleId)
        let query = CKQuery(recordType: Question.recordType, predicate: predicate)
        query.sortDescriptors = [NSSortDescriptor(key: "order", ascending: true)]

        let (results, _) = try await publicDB.records(matching: query)

        var questions: [Question] = []
        for (_, result) in results {
            if case .success(let record) = result,
               let question = Question(record: record) {
                questions.append(question)
            }
        }
        return questions
    }

    // MARK: - Answer

    func saveAnswer(_ answer: Answer) async throws {
        let record = answer.toRecord()
        try await publicDB.save(record)
    }

    func fetchAnswers(forDate date: String, inCircle circleId: String, questions: [Question]) async throws -> [Answer] {
        // 获取该圈子当天所有回答
        let questionIds = questions.map { $0.id }
        guard !questionIds.isEmpty else { return [] }

        let predicate = NSPredicate(format: "date == %@ AND questionId IN %@", date, questionIds)
        let query = CKQuery(recordType: Answer.recordType, predicate: predicate)

        let (results, _) = try await publicDB.records(matching: query)

        var answers: [Answer] = []
        for (_, result) in results {
            if case .success(let record) = result,
               let answer = Answer(record: record) {
                answers.append(answer)
            }
        }
        return answers
    }

    func updateAnswer(_ answer: Answer) async throws {
        let recordID = CKRecord.ID(recordName: answer.id)
        let record = try await publicDB.record(for: recordID)
        record["answer"] = answer.answer
        record["answeredAt"] = answer.answeredAt
        try await publicDB.save(record)
    }
}
