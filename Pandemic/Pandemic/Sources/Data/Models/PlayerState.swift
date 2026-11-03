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

    func discardCard(cardID: String) -> Self {
        PlayerState(
            playerId: self.playerId,
            hand: self.hand.filter { $0 != cardID },
            currentCityId: self.currentCityId
        )
    }

    func getCard(cardID: String) -> Self {
        PlayerState(
            playerId: self.playerId,
            hand: self.hand + [cardID],
            currentCityId: self.currentCityId
        )
    }
}
