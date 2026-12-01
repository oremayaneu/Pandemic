import Combine
import Foundation

class InfectionCardDeckViewModel: ObservableObject {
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

    private let mapRepository: MapRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository

    // MARK: - Initialization

    init(mapRepository: MapRepository = MapRepository(),
         infectionCardDeckRepository: InfectionCardDeckRepository = .shared) {
        self.mapRepository = mapRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository

        if let loaded = self.infectionCardDeckRepository.load() {
            drawPileIDs = loaded.drawPile
            discardPileIDs = loaded.discardPile
        }

        subscribeToInfectionCardDeckChanges()
    }

    // MARK: - Action

    func getCity(from id: String) -> City? {
        mapRepository.getCity(cityID: id)
    }

    func discardPileTapped() {
        guard discardPileCount > 0 else { return }
        showDiscardPopover = true
    }
}
