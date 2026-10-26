import Combine
import Foundation

class PlayerCardDeckViewModel: ObservableObject {
    // MARK: - State

    @Published var drawPileIDs: [String] = []
    @Published var discardPileIDs: [String] = []

    // MARK: - Property

    var drawPileCount: Int {
        drawPileIDs.count
    }

    var discardPileCount: Int {
        discardPileIDs.count
    }

    var discardCards: [PlayerCard] {
        discardPileIDs.map {
            PlayerCard(id: $0)
        }
    }

    // MARK: - Publisher

    private func subscribeToPlayerCardDeckChanges() {
        playerCardDeckRepository.statePublisher
            .compactMap { $0?.drawPile }
            .assign(to: &$drawPileIDs)

        playerCardDeckRepository.statePublisher
            .compactMap { $0?.discardPile }
            .assign(to: &$discardPileIDs)
    }

    // MARK: - Dependency

    private let playerCardDeckRepository: PlayerCardDeckRepository

    // MARK: - Initialization

    init(playerCardDeckRepository: PlayerCardDeckRepository? = nil) {
        self.playerCardDeckRepository = playerCardDeckRepository ?? PlayerCardDeckRepository()

        if let loaded = self.playerCardDeckRepository.load() {
            drawPileIDs = loaded.drawPile
            discardPileIDs = loaded.discardPile
        }

        subscribeToPlayerCardDeckChanges()
    }
}
