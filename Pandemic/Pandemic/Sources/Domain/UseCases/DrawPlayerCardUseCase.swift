final class DrawPlayerCardUseCase {
    // MARK: - Dependency

    private let playerCardDeckRepository: PlayerCardDeckRepository
    private let playerStateRepository: PlayerStateRepository
    private let infectionStateRepository: InfectionStateRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository

    // MARK: - Initialization

    init(
        playerCardDeckRepository: PlayerCardDeckRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        infectionStateRepository: InfectionStateRepository = .shared,
        infectionCardDeckRepository: InfectionCardDeckRepository = .shared
    ) {
        self.playerCardDeckRepository = playerCardDeckRepository
        self.playerStateRepository = playerStateRepository
        self.infectionStateRepository = infectionStateRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository
    }

    // MARK: - Execute
    /// 手札に追加する
    func execute(playerID: String) {
        guard let cardID = playerCardDeckRepository.drawCard() else {
            // TODO: 引けない場合は敗北
            return
        }
        // エピデミックカードの場合は手札に追加せず、エピデミックの処理を開始
        switch PlayerCard(id: cardID).type {
        case .epidemic:
            handleEpidemic()
        default:
            playerStateRepository.getCard(playerID: playerID, cardID: cardID)
        }
    }

    private func handleEpidemic() {
        // 1. 感染率の上昇
        infectionStateRepository.increaseRate()
        // 2. 感染
        let lastInfectionCardID = infectionCardDeckRepository.handleInfect()
        // TODO: キューブ配置
        // 3. 度合いの増加
        infectionCardDeckRepository.handleIntensify()
    }
}
