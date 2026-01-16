import Foundation
import CloudKit

struct Circle: Identifiable, Codable, Sendable {
    let id: String
    var name: String
    var inviteCode: String
    var createdBy: String
    var createdAt: Date

    init(id: String = UUID().uuidString,
         name: String,
         inviteCode: String = "",
         createdBy: String,
         createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.inviteCode = inviteCode.isEmpty ? Circle.generateInviteCode() : inviteCode
        self.createdBy = createdBy
        self.createdAt = createdAt
    }

    static func generateInviteCode() -> String {
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"  // 去掉容易混淆的字符
        return String((0..<6).map { _ in characters.randomElement()! })
    }
}

extension Circle {
    static let recordType = "Circle"

    init?(record: CKRecord) {
        guard let name = record["name"] as? String,
              let inviteCode = record["inviteCode"] as? String,
              let createdBy = record["createdBy"] as? String else {
            return nil
        }
        self.id = record.recordID.recordName
        self.name = name
        self.inviteCode = inviteCode
        self.createdBy = createdBy
        self.createdAt = record.creationDate ?? Date()
    }

    func toRecord() -> CKRecord {
        let record = CKRecord(recordType: Circle.recordType, recordID: CKRecord.ID(recordName: id))
        record["name"] = name
        record["inviteCode"] = inviteCode
        record["createdBy"] = createdBy
        return record
    }
}
