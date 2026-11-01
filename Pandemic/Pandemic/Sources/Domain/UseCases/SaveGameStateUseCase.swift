import Foundation

final class SaveGameStateUseCase {
    // MARK: - Dependency

    private let playerCardDeckRepository: PlayerCardDeckRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository
    private let playerStateRepository: PlayerStateRepository
    private let cityStateRepository: CityStateRepository
    private let outbreakStateRepository: OutbreakStateRepository
    private let infectionStateRepository: InfectionStateRepository
    private let curesStateRepository: CuresStateRepository
    private let currentTurnRepository: CurrentTurnRepository

    // MARK: - Initialization

    init(
        playerCardDeckRepository: PlayerCardDeckRepository = .shared,
        infectionCardDeckRepository: InfectionCardDeckRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        outbreakStateRepository: OutbreakStateRepository = .shared,
        infectionStateRepository: InfectionStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
        currentTurnRepository: CurrentTurnRepository = .shared
    ) {
        self.playerCardDeckRepository = playerCardDeckRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository
        self.playerStateRepository = playerStateRepository
        self.cityStateRepository = cityStateRepository
        self.outbreakStateRepository = outbreakStateRepository
        self.infectionStateRepository = infectionStateRepository
        self.curesStateRepository = curesStateRepository
        self.currentTurnRepository = currentTurnRepository
    }

    // MARK: - Execute
    /// キャッシュからロードし、DBに書き込みを行う
    func execute() {
        if let outbreakState = outbreakStateRepository.load() {
            outbreakStateRepository.save(outbreakState)
        }
        if let infectionState = infectionStateRepository.load() {
            infectionStateRepository.save(infectionState)
        }
        if let cityStates = cityStateRepository.load() {
            cityStateRepository.save(cityStates)
        }
        if let curesState = curesStateRepository.load() {
            curesStateRepository.save(curesState)
        }
        if let infectionDeck = infectionCardDeckRepository.load() {
            infectionCardDeckRepository.save(infectionDeck)
        }
        if let playerCardDeck = playerCardDeckRepository.load() {
            playerCardDeckRepository.save(playerCardDeck)
        }
        if let playerStates = playerStateRepository.load() {
            playerStateRepository.save(playerStates)
        }
        if let currentTurn = currentTurnRepository.load() {
            currentTurnRepository.save(currentTurn)
        }
    }
}
