import Foundation
import CloudKit

enum PushRule: String, Codable, CaseIterable, Sendable {
    case workday = "workday"   // 仅工作日
    case daily = "daily"       // 每天
    case custom = "custom"     // 自定义
}

struct Question: Identifiable, Codable, Sendable {
    let id: String
    var circleId: String
    var text: String
    var options: [String]
    var pushTime: String       // "09:30" 格式
    var pushRule: PushRule
    var isPreset: Bool
    var enabled: Bool
    var order: Int             // 排序用

    init(id: String = UUID().uuidString,
         circleId: String,
         text: String,
         options: [String],
         pushTime: String,
         pushRule: PushRule = .workday,
         isPreset: Bool = false,
         enabled: Bool = true,
         order: Int = 0) {
        self.id = id
        self.circleId = circleId
        self.text = text
        self.options = options
        self.pushTime = pushTime
        self.pushRule = pushRule
        self.isPreset = isPreset
        self.enabled = enabled
        self.order = order
    }

    // 预设问题
    static func presetQuestions(circleId: String) -> [Question] {
        return [
            Question(
                circleId: circleId,
                text: "来上班不？",
                options: ["来嘟", "不来噜", "晚点到喔"],
                pushTime: "09:30",
                pushRule: .workday,
                isPreset: true,
                order: 0
            ),
            Question(
                circleId: circleId,
                text: "出门了咩？",
                options: ["出了鸭", "还没嘞", "快了快了"],
                pushTime: "11:00",
                pushRule: .workday,
                isPreset: true,
                order: 1
            ),
            Question(
                circleId: circleId,
                text: "吃食堂不？",
                options: ["吃嘟", "不吃噜", "晚点到喔"],
                pushTime: "11:30",
                pushRule: .workday,
                isPreset: true,
                order: 2
            )
        ]
    }
}

extension Question {
    static let recordType = "Question"

    init?(record: CKRecord) {
        guard let circleId = record["circleId"] as? String,
              let text = record["text"] as? String,
              let options = record["options"] as? [String],
              let pushTime = record["pushTime"] as? String else {
            return nil
        }
        self.id = record.recordID.recordName
        self.circleId = circleId
        self.text = text
        self.options = options
        self.pushTime = pushTime
        self.pushRule = PushRule(rawValue: record["pushRule"] as? String ?? "workday") ?? .workday
        self.isPreset = record["isPreset"] as? Bool ?? false
        self.enabled = record["enabled"] as? Bool ?? true
        self.order = record["order"] as? Int ?? 0
    }

    func toRecord() -> CKRecord {
        let record = CKRecord(recordType: Question.recordType, recordID: CKRecord.ID(recordName: id))
        record["circleId"] = circleId
        record["text"] = text
        record["options"] = options
        record["pushTime"] = pushTime
        record["pushRule"] = pushRule.rawValue
        record["isPreset"] = isPreset
        record["enabled"] = enabled
        record["order"] = order
        return record
    }
}
