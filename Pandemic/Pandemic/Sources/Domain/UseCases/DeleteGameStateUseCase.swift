final class DeleteGameStateUseCase {
    // MARK: - Dependency

    private let playerRepository: PlayerRepository
    private let playerCardDeckRepository: PlayerCardDeckRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository
    private let playerStateRepository: PlayerStateRepository
    private let cityStateRepository: CityStateRepository
    private let outbreakStateRepository: OutbreakStateRepository
    private let infectionStateRepository: InfectionStateRepository
    private let curesStateRepository: CuresStateRepository
    private let currentTurnRepository: CurrentTurnRepository
    private let gameLogRepository: GameLogRepository

    // MARK: - Initialization

    init(
        playerRepository: PlayerRepository = .shared,
        playerCardDeckRepository: PlayerCardDeckRepository = .shared,
        infectionCardDeckRepository: InfectionCardDeckRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        outbreakStateRepository: OutbreakStateRepository = .shared,
        infectionStateRepository: InfectionStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
        currentTurnRepository: CurrentTurnRepository = .shared,
        gameLogRepository: GameLogRepository = .shared
    ) {
        self.playerRepository = playerRepository
        self.playerCardDeckRepository = playerCardDeckRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository
        self.playerStateRepository = playerStateRepository
        self.cityStateRepository = cityStateRepository
        self.outbreakStateRepository = outbreakStateRepository
        self.infectionStateRepository = infectionStateRepository
        self.curesStateRepository = curesStateRepository
        self.currentTurnRepository = currentTurnRepository
        self.gameLogRepository = gameLogRepository
    }

    // MARK: - Execute
    /// キャッシュからロードし、DBに書き込みを行う
    func execute() {
        playerRepository.delete()
        outbreakStateRepository.delete()
        infectionStateRepository.delete()
        cityStateRepository.delete()
        curesStateRepository.delete()
        infectionCardDeckRepository.delete()
        playerCardDeckRepository.delete()
        playerStateRepository.delete()
        currentTurnRepository.delete()
        gameLogRepository.delete()
    }
}
