import Combine
import Foundation

class InfectionCardDeckViewModel: ObservableObject {
    // MARK: - State

    @Published var deckCount: Int = 0
    @Published var discardPileCount: Int = 0

    // MARK: - Publisher

    private func subscribeToInfectionCardDeckChanges() {
        infectionCardDeckRepository.statePublisher
            .compactMap { $0?.drawPile.count }
            .assign(to: &$deckCount)

        infectionCardDeckRepository.statePublisher
            .compactMap { $0?.discardPile.count }
            .assign(to: &$discardPileCount)
    }

    // MARK: - Dependency

    private let infectionCardDeckRepository: InfectionCardDeckRepository

    // MARK: - Initialization

    init(infectionCardDeckRepository: InfectionCardDeckRepository? = nil) {
        self.infectionCardDeckRepository = infectionCardDeckRepository ?? InfectionCardDeckRepository()

        if let loaded = self.infectionCardDeckRepository.load() {
            deckCount = loaded.drawPile.count
            discardPileCount = loaded.discardPile.count
        }

        subscribeToInfectionCardDeckChanges()
    }
}
