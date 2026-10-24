import Combine
import Foundation

class CurrentPlayerViewModel: ObservableObject {
    // MARK: - State

    @Published var currentPlayer: Player?

    // MARK: - Publisher

    private func subscribeToCurrentPlayerChanges() {
        currentTurnRepository.statePublisher
            .compactMap { $0?.currentPlayerId }
            .flatMap { [weak self] currentPlayerId -> AnyPublisher<Player?, Never> in
                guard let self else { return Just(nil).eraseToAnyPublisher() }
                return self.playerRepository.statePublisher
                    .compactMap { players -> Player? in
                        players?.first { $0.id == currentPlayerId }
                    }
                    .eraseToAnyPublisher()
            }
            .assign(to: &$currentPlayer)
    }

    // MARK: - Dependency

    private let currentTurnRepository: CurrentTurnRepository
    private let playerRepository: PlayerRepository

    // MARK: - Initialization

    init(
        currentTurnRepository: CurrentTurnRepository? = nil,
        playerRepository: PlayerRepository? = nil
    ) {
        self.currentTurnRepository = currentTurnRepository ?? CurrentTurnRepository()
        self.playerRepository = playerRepository ?? PlayerRepository()

        if let loaded = self.currentTurnRepository.load() {
            if let players = self.playerRepository.load() {
                currentPlayer = players.first { $0.id == loaded.currentPlayerId }
            }
        }

        subscribeToCurrentPlayerChanges()
    }
}
