import Combine
import Foundation

class InfectionCardDeckViewModel: ObservableObject {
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

    // MARK: - Publisher

    private func subscribeToInfectionCardDeckChanges() {
        infectionCardDeckRepository.statePublisher
            .compactMap { $0?.drawPile }
            .assign(to: &$drawPileIDs)

        infectionCardDeckRepository.statePublisher
            .compactMap { $0?.discardPile }
            .assign(to: &$discardPileIDs)
    }

    // MARK: - Dependency

    private let infectionCardDeckRepository: InfectionCardDeckRepository

    // MARK: - Initialization

    init(infectionCardDeckRepository: InfectionCardDeckRepository? = nil) {
        self.infectionCardDeckRepository = infectionCardDeckRepository ?? InfectionCardDeckRepository()

        if let loaded = self.infectionCardDeckRepository.load() {
            drawPileIDs = loaded.drawPile
            discardPileIDs = loaded.discardPile
        }

        subscribeToInfectionCardDeckChanges()
    }
}
