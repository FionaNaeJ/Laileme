import Foundation
import CloudKit

struct User: Identifiable, Codable, Sendable {
    let id: String
    var appleUserId: String
    var nickname: String
    var avatarEmoji: String  // 用 emoji 做头像，简单可爱
    var circleId: String?

    init(id: String = UUID().uuidString,
         appleUserId: String,
         nickname: String,
         avatarEmoji: String = "🐱",
         circleId: String? = nil) {
        self.id = id
        self.appleUserId = appleUserId
        self.nickname = nickname
        self.avatarEmoji = avatarEmoji
        self.circleId = circleId
    }
}

// CloudKit 转换
extension User {
    static let recordType = "User"

    init?(record: CKRecord) {
        guard let appleUserId = record["appleUserId"] as? String,
              let nickname = record["nickname"] as? String else {
            return nil
        }
        self.id = record.recordID.recordName
        self.appleUserId = appleUserId
        self.nickname = nickname
        self.avatarEmoji = record["avatarEmoji"] as? String ?? "🐱"
        self.circleId = record["circleId"] as? String
    }

    func toRecord() -> CKRecord {
        let record = CKRecord(recordType: User.recordType, recordID: CKRecord.ID(recordName: id))
        record["appleUserId"] = appleUserId
        record["nickname"] = nickname
        record["avatarEmoji"] = avatarEmoji
        record["circleId"] = circleId
        return record
    }
}
