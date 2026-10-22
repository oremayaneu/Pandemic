import Foundation

struct PlayerState: Codable {
    let playerId: String
    var hand: [String]
    var currentCityId: String

    init(
        playerId: String,
        hand: [String] = [],
        currentCityId: String = ""
    ) {
        self.playerId = playerId
        self.hand = hand
        self.currentCityId = currentCityId
    }
}
