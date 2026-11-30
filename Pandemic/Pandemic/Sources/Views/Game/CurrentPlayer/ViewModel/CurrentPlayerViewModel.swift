import Combine
import Foundation

class CurrentPlayerViewModel: ObservableObject {
    // MARK: - Property

    private let players: [Player]

    // MARK: - State

    @Published var currentPlayer: Player?

    // MARK: - Publisher

    private func subscribeToCurrentPlayerChanges() {
        currentTurnRepository.statePublisher
            .compactMap { $0?.currentPlayerId }
            .removeDuplicates()
            .sink { [weak self] id in
                guard let self else { return }
                getCurrentPlayer(from: id)
            }
            .store(in: &cancellables)
    }

    // MARK: - Dependency

    private let currentTurnRepository: CurrentTurnRepository
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    init(
        currentTurnRepository: CurrentTurnRepository = .shared,
        playerRepository: PlayerRepository = .shared
    ) {
        self.currentTurnRepository = currentTurnRepository

        self.players = playerRepository.load() ?? []

        guard let currentTurn = self.currentTurnRepository.load() else { return }
        self.currentPlayer = players.first { $0.id == currentTurn.currentPlayerId }

        subscribeToCurrentPlayerChanges()
    }

    // MARK: - Private

    private func getCurrentPlayer(from playerID: String) {
        currentPlayer = players.first { $0.id == playerID }
    }
}
