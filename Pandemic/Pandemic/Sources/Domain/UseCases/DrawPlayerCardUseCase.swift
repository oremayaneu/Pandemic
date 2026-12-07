import SwiftUI

final class DrawPlayerCardUseCase {
    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let playerCardDeckRepository: PlayerCardDeckRepository
    private let playerStateRepository: PlayerStateRepository
    private let infectionStateRepository: InfectionStateRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository

    private let setVirusCubeUseCase: SetVirusCubeUseCase

    private let userInputPort: UserInputCoordinator

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        playerCardDeckRepository: PlayerCardDeckRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        infectionStateRepository: InfectionStateRepository = .shared,
        infectionCardDeckRepository: InfectionCardDeckRepository = .shared,
        setVirusCubeUseCase: SetVirusCubeUseCase = SetVirusCubeUseCase()
    ) {
        self.mapRepository = mapRepository
        self.playerCardDeckRepository = playerCardDeckRepository
        self.playerStateRepository = playerStateRepository
        self.infectionStateRepository = infectionStateRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository

        self.setVirusCubeUseCase = setVirusCubeUseCase

        self.userInputPort = .shared
    }

    // MARK: - Execute
    /// 手札に2枚追加する
    func execute(playerID: String) async {
        guard let cardID1 = playerCardDeckRepository.drawCard(),
              let cardID2 = playerCardDeckRepository.drawCard()
        else {
            // 敗北
            NotificationCenter.default.post(
                name: Notification.Name("GameSet"),
                object: self,
                userInfo: ["status": GameStatus.lost, "reason": "プレイヤーカードが不足した"]
            )
            return
        }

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
                isProcessedEpidemic = true
            default:
                playerStateRepository.getCard(playerID: playerID, cardID: cardID)
            }
        }
    }

    // MARK: - Private

    private func handleEpidemic() async {
        // 1. 感染率の上昇
        infectionStateRepository.increaseRate()
        try? await Task.sleep(for: .seconds(1))
        // 2. 感染
        guard let lastInfectionCardID = infectionCardDeckRepository.drawLastCard(),
              let virusColor = mapRepository.getCity(cityID: lastInfectionCardID)?.color
        else { return }
        await setVirusCubeUseCase.execute(cityID: lastInfectionCardID, color: virusColor, num: 3)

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
}
