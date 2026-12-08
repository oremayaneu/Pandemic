import Combine

class GameHistoryViewModel: ObservableObject {
    // MARK: - State

    @Published var gameLogs: [GameLog] = []

    // MARK: - Publisher

    private func subscribeToInfectionStateChanges() {
        gameLogRepository.statePublisher
            .compactMap { $0 }
            .assign(to: &$gameLogs)
    }

    // MARK: - Dependency

    private let gameLogRepository: GameLogRepository

    // MARK: - Initialization

    init(gameLogRepository: GameLogRepository = .shared) {
        self.gameLogRepository = gameLogRepository

        gameLogs = self.gameLogRepository.load()

        subscribeToInfectionStateChanges()
    }
}
