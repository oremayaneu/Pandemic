import Combine
import Foundation

class PlayerCardDeckViewModel: ObservableObject {
    // MARK: - State

    @Published var drawPileIDs: [String] = []
    @Published var discardPileIDs: [String] = []
    @Published var showDiscardPopover = false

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

    private let mapRepository: MapRepository
    private let playerCardDeckRepository: PlayerCardDeckRepository

    // MARK: - Initialization

    init(mapRepository: MapRepository = MapRepository(),
         playerCardDeckRepository: PlayerCardDeckRepository = .shared) {
        self.mapRepository = mapRepository
        self.playerCardDeckRepository = playerCardDeckRepository

        if let loaded = self.playerCardDeckRepository.load() {
            drawPileIDs = loaded.drawPile
            discardPileIDs = loaded.discardPile
        }

        subscribeToPlayerCardDeckChanges()
    }

    // MARK: - Action

    func getCity(from cityID: String) -> City? {
        mapRepository.getCity(cityID: cityID)
    }

    func discardPileTapped() {
        guard discardPileCount > 0 else { return }
        showDiscardPopover = true
    }
}
