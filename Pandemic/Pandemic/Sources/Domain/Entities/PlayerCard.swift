import Foundation

struct PlayerCard: Identifiable, Codable {
    let id: String
    var isExtraCard: Bool = false

    enum CardType: String, Codable {
        case city
        case event
        case epidemic
    }

    var type: CardType {
        if id.contains("epidemic") {
            return .epidemic
        } else if id.contains("event") {
            return .event
        } else {
            return .city
        }
    }
}
