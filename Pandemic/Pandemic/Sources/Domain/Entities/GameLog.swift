import Foundation

struct GameLog: Codable, Identifiable {
    let id: UUID
    let message: String
    let group: LogGroup
    let createdAt: Date

    enum LogGroup: Codable {
        case player
        case virus
    }

    init(
        id: UUID = UUID(),
        message: String,
        group: LogGroup,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.message = message
        self.group = group
        self.createdAt = createdAt
    }

    var displayDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy/MM/dd HH:mm"

        return formatter.string(from: self.createdAt)
    }
}
