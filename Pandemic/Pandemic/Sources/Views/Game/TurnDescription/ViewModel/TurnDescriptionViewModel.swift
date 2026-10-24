import Combine
import Foundation

class TurnDescriptionViewModel: ObservableObject {
    // MARK: - State

    @Published var phase: Phase = .action

    // MARK: - Publisher

    private func subscribeToPhaseChanges() {
        currentTurnRepository.statePublisher
            .compactMap { $0?.phase }
            .assign(to: &$phase)
    }

    // MARK: - Dependency

    private let currentTurnRepository: CurrentTurnRepository

    // MARK: - Initialization

    init(currentTurnRepository: CurrentTurnRepository? = nil) {
        self.currentTurnRepository = currentTurnRepository ?? CurrentTurnRepository()

        if let loaded = self.currentTurnRepository.load() {
            phase = loaded.phase
        }

        subscribeToPhaseChanges()
    }
}
