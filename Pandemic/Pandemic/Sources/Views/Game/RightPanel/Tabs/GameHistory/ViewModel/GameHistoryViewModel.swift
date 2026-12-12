import Combine

class GameHistoryViewModel: ObservableObject {
    // MARK: - State

    @Published var gameLogs: [GameLog] = []
    @Published var searchText = ""

    /// 検索文言で絞り込んだログ。空文字なら全件
    var filteredLogs: [GameLog] {
        guard !searchText.isEmpty else { return gameLogs }
        return gameLogs.filter { $0.message.contains(searchText) }
    }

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
