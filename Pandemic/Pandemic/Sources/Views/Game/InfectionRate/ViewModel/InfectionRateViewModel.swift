import Combine
import Foundation

class InfectionRateViewModel: ObservableObject {
    // MARK: - State

    @Published var infectionRatePosition: Int = 1

    // MARK: - Publisher

    private func subscribeToInfectionStateChanges() {
        infectionStateRepository.statePublisher
            .compactMap { $0?.infectionRatePosition }
            .assign(to: &$infectionRatePosition)
    }

    // MARK: - Dependency

    private let infectionStateRepository: InfectionStateRepository

    // MARK: - Initialization

    init(infectionStateRepository: InfectionStateRepository = .shared) {
        self.infectionStateRepository = infectionStateRepository

        if let loaded = self.infectionStateRepository.load() {
            infectionRatePosition = loaded.infectionRatePosition
        }

        subscribeToInfectionStateChanges()
    }
}
