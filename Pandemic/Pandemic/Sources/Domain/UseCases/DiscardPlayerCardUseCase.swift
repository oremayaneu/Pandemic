final class DiscardPlayerCardUseCase {
    // MARK: - Dependency

    private let playerCardDeckRepository: PlayerCardDeckRepository
    private let playerStateRepository: PlayerStateRepository

    // MARK: - Initialization

    init(
        playerCardDeckRepository: PlayerCardDeckRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared
    ) {
        self.playerCardDeckRepository = playerCardDeckRepository
        self.playerStateRepository = playerStateRepository
    }

    // MARK: - Execute
    /// 手札から削除する。shouldAddDiscardPileがtrueなら捨て札に追加する
    func execute(playerID: String, cardID: String, shouldAddDiscardPile: Bool = true) {
        playerStateRepository.discardCard(playerID: playerID, cardID: cardID)
        guard shouldAddDiscardPile else { return }
        playerCardDeckRepository.discardCard(cardID: cardID)
    }
}
