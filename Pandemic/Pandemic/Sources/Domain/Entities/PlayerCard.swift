import Foundation

struct PlayerCard: Identifiable, Codable {
    let id: String
    let type: CardType
    let cityId: String?
    let eventId: Event?

    enum CardType: String, Codable {
        case city
        case event
        case epidemic
    }

    enum Event: String, Codable {
        case airlift
        case governmentGrant
        case forecast
        case resilientPopulation
        case oneQuietNight
    }

    init(id: String, type: CardType, cityId: String? = nil, eventId: Event? = nil) {
        self.id = id
        self.type = type
        self.cityId = cityId
        self.eventId = eventId
    }
}
