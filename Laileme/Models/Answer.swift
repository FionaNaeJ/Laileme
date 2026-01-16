import Foundation
import CloudKit

struct Answer: Identifiable, Codable, Sendable {
    let id: String
    var questionId: String
    var userId: String
    var date: String           // "2025-01-16" 格式
    var answer: String
    var answeredAt: Date

    init(id: String = UUID().uuidString,
         questionId: String,
         userId: String,
         date: String = "",
         answer: String,
         answeredAt: Date = Date()) {
        self.id = id
        self.questionId = questionId
        self.userId = userId
        self.date = date.isEmpty ? Answer.todayString() : date
        self.answer = answer
        self.answeredAt = answeredAt
    }

    static func todayString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}

extension Answer {
    static let recordType = "Answer"

    init?(record: CKRecord) {
        guard let questionId = record["questionId"] as? String,
              let userId = record["userId"] as? String,
              let date = record["date"] as? String,
              let answer = record["answer"] as? String else {
            return nil
        }
        self.id = record.recordID.recordName
        self.questionId = questionId
        self.userId = userId
        self.date = date
        self.answer = answer
        self.answeredAt = record["answeredAt"] as? Date ?? Date()
    }

    func toRecord() -> CKRecord {
        let record = CKRecord(recordType: Answer.recordType, recordID: CKRecord.ID(recordName: id))
        record["questionId"] = questionId
        record["userId"] = userId
        record["date"] = date
        record["answer"] = answer
        record["answeredAt"] = answeredAt
        return record
    }
}
