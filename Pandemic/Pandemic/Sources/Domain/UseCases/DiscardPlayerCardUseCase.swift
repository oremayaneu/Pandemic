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
    /// 手札から削除し、捨て札に追加する
    func execute(playerID: String, cardID: String) {
        playerCardDeckRepository.discardCard(cardID: cardID)
        playerStateRepository.discardCard(playerID: playerID, cardID: cardID)
    }
}
