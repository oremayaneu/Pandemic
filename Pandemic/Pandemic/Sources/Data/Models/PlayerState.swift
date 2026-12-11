struct PlayerState: Codable {
    let playerId: String
    var hand: [String]
    var currentCityId: String
    var extraCardID: String?

    init(
        playerId: String,
        hand: [String] = [],
        currentCityId: String = "",
        extraCardID: String? = nil
    ) {
        self.playerId = playerId
        self.hand = hand
        self.currentCityId = currentCityId
        self.extraCardID = extraCardID
    }

    func discardCard(cardID: String) -> Self {
        PlayerState(
            playerId: self.playerId,
            hand: self.hand.filter { $0 != cardID },
            currentCityId: self.currentCityId,
            extraCardID: self.extraCardID
        )
    }

    func discardExtraCard(cardID: String) -> Self {
        guard extraCardID == cardID else { return self }
        return PlayerState(
            playerId: self.playerId,
            hand: self.hand,
            currentCityId: self.currentCityId,
            extraCardID: nil
        )
    }

    func getCard(cardID: String) -> Self {
        PlayerState(
            playerId: self.playerId,
            hand: self.hand + [cardID],
            currentCityId: self.currentCityId,
            extraCardID: self.extraCardID
        )
    }

    func getExtraCard(cardID: String) -> Self {
        // 保管できるのは1枚まで。保管中は上書きしない
        guard extraCardID == nil else { return self }
        return PlayerState(
            playerId: self.playerId,
            hand: self.hand,
            currentCityId: self.currentCityId,
            extraCardID: cardID
        )
    }
}
