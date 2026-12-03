struct PlayerState: Codable {
    let playerId: String
    var hand: [String]
    var currentCityId: String
    var extraCard: String?

    init(
        playerId: String,
        hand: [String] = [],
        currentCityId: String = "",
        extraCard: String? = nil
    ) {
        self.playerId = playerId
        self.hand = hand
        self.currentCityId = currentCityId
        self.extraCard = extraCard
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

    func getExtraCard(cardID: String) -> Self {
        PlayerState(
            playerId: self.playerId,
            hand: self.hand,
            currentCityId: self.currentCityId,
            extraCard: cardID
        )
    }
}
