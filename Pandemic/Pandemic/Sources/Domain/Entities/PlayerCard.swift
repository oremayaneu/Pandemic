import Foundation

struct PlayerCard: Identifiable, Codable {
    let id: String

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
