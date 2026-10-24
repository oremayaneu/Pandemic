import Combine
import Foundation

class PlayerCardDeckViewModel: ObservableObject {
    // MARK: - State

    @Published var deckCount: Int = 0
    @Published var discardPileCount: Int = 0

    // MARK: - Publisher

    private func subscribeToPlayerCardDeckChanges() {
        playerCardDeckRepository.statePublisher
            .compactMap { $0?.drawPile.count }
            .assign(to: &$deckCount)

        playerCardDeckRepository.statePublisher
            .compactMap { $0?.discardPile.count }
            .assign(to: &$discardPileCount)
    }

    // MARK: - Dependency

    private let playerCardDeckRepository: PlayerCardDeckRepository

    // MARK: - Initialization

    init(playerCardDeckRepository: PlayerCardDeckRepository? = nil) {
        self.playerCardDeckRepository = playerCardDeckRepository ?? PlayerCardDeckRepository()

        if let loaded = self.playerCardDeckRepository.load() {
            deckCount = loaded.drawPile.count
            discardPileCount = loaded.discardPile.count
        }

        subscribeToPlayerCardDeckChanges()
    }
}
