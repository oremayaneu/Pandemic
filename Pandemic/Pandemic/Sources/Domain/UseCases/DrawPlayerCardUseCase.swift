import SwiftUI

final class DrawPlayerCardUseCase {
    // MARK: - Property

    private var gameStatus: GameStatus = .playing

    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let playerCardDeckRepository: PlayerCardDeckRepository
    private let playerStateRepository: PlayerStateRepository
    private let infectionStateRepository: InfectionStateRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository
    private let gameLogRepository: GameLogRepository

    private let setVirusCubeUseCase: SetVirusCubeUseCase
    private let checkGameStatusUseCase: CheckGameStatusUseCase

    private let userInputPort: UserInputCoordinator

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        playerCardDeckRepository: PlayerCardDeckRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        infectionStateRepository: InfectionStateRepository = .shared,
        infectionCardDeckRepository: InfectionCardDeckRepository = .shared,
        gameLogRepository: GameLogRepository = .shared,
        setVirusCubeUseCase: SetVirusCubeUseCase = SetVirusCubeUseCase(),
        checkGameStatusUseCase: CheckGameStatusUseCase = CheckGameStatusUseCase()
    ) {
        self.mapRepository = mapRepository
        self.playerCardDeckRepository = playerCardDeckRepository
        self.playerStateRepository = playerStateRepository
        self.infectionStateRepository = infectionStateRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository
        self.gameLogRepository = gameLogRepository

        self.setVirusCubeUseCase = setVirusCubeUseCase
        self.checkGameStatusUseCase = checkGameStatusUseCase

        self.userInputPort = .shared
    }

    // MARK: - Execute
    /// 手札に2枚追加する
    func execute(playerID: String) async -> GameStatus {
        gameStatus = checkGameStatusUseCase.execute(context: .beforePlayerCardDraw)
        guard gameStatus == .playing,
              let cardID1 = playerCardDeckRepository.drawCard(),
              let cardID2 = playerCardDeckRepository.drawCard()
        else { return gameStatus }

        var isProcessedEpidemic = false

        for cardID in [cardID1, cardID2] {
            // エピデミックカードの場合は手札に追加せず、エピデミックの処理を開始
            switch PlayerCard(id: cardID).type {
            case .epidemic:
                // 2連続でエピデミックを処理する場合、イベントカードの使用を許可
                if isProcessedEpidemic && existsPlayerHasAnyEventCard() {
                    let _ = await userInputPort.request(.confirmAnyEventWhileTwoEpidemics)
                }

                await handleEpidemic()
                guard gameStatus == .playing else { return gameStatus }
                isProcessedEpidemic = true
            default:
                playerStateRepository.getCard(playerID: playerID, cardID: cardID)
            }
        }

        addGameLog(playerID: playerID, cardID1: cardID1, cardID2: cardID2)
        return gameStatus
    }

    // MARK: - Private

    private func handleEpidemic() async {
        // 1. 感染率の上昇
        infectionStateRepository.increaseRate()
        let afterRate = infectionStateRepository.load()?.infectionRatePosition ?? 0
        gameLogRepository.addLog(log: GameLog(message: "エピデミックにより感染率が\(afterRate)になった", group: .virus))
        try? await Task.sleep(for: .seconds(1))
        // 2. 感染
        guard let lastInfectionCardID = infectionCardDeckRepository.drawLastCard(),
              let virusColor = mapRepository.getCity(cityID: lastInfectionCardID)?.color
        else { return }
        gameStatus = await setVirusCubeUseCase.execute(cityID: lastInfectionCardID, color: virusColor, num: 3)
        guard gameStatus == .playing else { return }

        // 人口回復カードがある場合は、使用の可否をUI側に要求
        if existsPlayerHasResilientPopulationCard() {
            let _ = await userInputPort.request(.confirmResilientPopulation)
        }

        // 3. 度合いの増加
        infectionCardDeckRepository.handleIntensify()
    }

    private func existsPlayerHasAnyEventCard() -> Bool {
        guard let playerStates = playerStateRepository.load() else { return false }
        for (_, state) in playerStates {
            guard state.extraCardID == nil else { return true }
            for cardID in state.hand {
                if PlayerCard(id: cardID).type == .event {
                    return true
                }
            }
        }
        return false
    }

    private func existsPlayerHasResilientPopulationCard() -> Bool {
        guard let playerStates = playerStateRepository.load() else { return false }
        let cardID = "event_resilient_population"
        for (_, state) in playerStates {
            if state.hand.contains(cardID) || state.extraCardID == cardID {
                return true
            }
        }
        return false
    }

    private func addGameLog(playerID: String, cardID1: String, cardID2: String) {
        let card1 = PlayerCard(id: cardID1)
        let card2 = PlayerCard(id: cardID2)

        for card in [card1, card2] {
            let message: String
            switch card.type {
            case .city:
                guard let city = mapRepository.getCity(cityID: card.id) else { return }
                message = "\(playerID)が都市カード (\(city.name)) を引いた"
            case .event:
                guard let event = Event.from(card.id) else { return }
                message = "\(playerID)がイベントカード (\(event.title)) を引いた"
            case .epidemic:
                message = "\(playerID)がエピデミックカードを引いた"
            }
            let gameLog = GameLog(message: message, group: .player)
            gameLogRepository.addLog(log: gameLog)
        }
    }
}
