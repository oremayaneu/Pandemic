import SwiftUI
import Combine
import Foundation

final class ActionBottomSheetViewModel: ObservableObject {

    // MARK: - State

    @Published var isLoading = false
    @Published var currentTurn: CurrentTurn?
    @Published var playerHandList: [String: [PlayerCard]]?
    @Published var cityStates: [String: CityState]?
    @Published var curesState: CuresState?
    @Published var playerHasExcessCard: Player?
    @Published var showsDiscoverCureSheet = false
    @Published var selectedDiscoverCureColor: VirusColor?
    @Published var showsFinishActionDialog = false
    @Published var showsSkillDialog = false
    /// 通信指令が他のコマを動かす際の被動作プレイヤー
    @Published var controlledPlayerID: String?
    /// Domain層からUI層へのリクエスト種別
    @Published var userInputRequest: UserInputCoordinator.UserInputRequest?
    /// 連続エピデミックの処理の前にイベントカードを使用したいか
    @Published var canUseEventCardBeforeEpidemic = false
    @Published var alertState: AlertState?

    // MARK: - Property

    var players: [Player]?

    var currentPlayer: Player? {
        guard let playerID = currentTurn?.currentPlayerId else { return nil }
        return playerRepository.getPlayer(id: playerID)
    }

    /// 全プレイヤーの現在地
    var currentCities: [String: City] {
        guard let players,
              let playerStates = playerStateRepository.load()
        else { return [:] }
        
        var cities: [String: City] = [:]
        for player in players {
            guard let currentCityID = playerStates[player.id]?.currentCityId else { continue }
            cities[player.id] = mapRepository.getCity(cityID: currentCityID)
        }
        return cities
    }

    var allCities: [City] {
        mapRepository.getAllCities()
    }


    /// プレイヤーカードドローボタンのタイトル
    var playerCardDrawButtonTitle: String {
        canUseEventCardBeforeEpidemic ? "エピデミックの解決を再開する" : "プレイヤーカードを引く"
    }

    // MARK: - Publisher

    private func subscribeToCurrentTurnChanges() {
        currentTurnRepository.statePublisher
            .compactMap { $0 }
            .assign(to: &$currentTurn)
    }

    private func subscribeToPlayerHandChanges() {
        playerStateRepository.statePublisher
            .compactMap { playerStates in
                playerStates?.mapValues { playerState in
                    playerState.hand.map {
                        PlayerCard(id: $0)
                    }
                }
            }
            .sink { [weak self] playerHandList in
                self?.playerHandList = playerHandList
                self?.checkPlayerCardNum()
            }
            .store(in: &cancellables)
    }

    private func subscribeToCityStatesChanges() {
        cityStateRepository.statePublisher
            .compactMap { $0 }
            .assign(to: &$cityStates)
    }

    private func subscribeToCuresStateChanges() {
        curesStateRepository.statePublisher
            .compactMap { $0 }
            .assign(to: &$curesState)
    }

    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let currentTurnRepository: CurrentTurnRepository
    private let playerStateRepository: PlayerStateRepository
    private let playerRepository: PlayerRepository
    private let playerCardDeckRepository: PlayerCardDeckRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository
    private let cityStateRepository: CityStateRepository
    private let curesStateRepository: CuresStateRepository
    private let gameLogRepository: GameLogRepository

    private let movePlayerUseCase: MovePlayerUseCase
    private let buildResearchStationUseCase: BuildResearchStationUseCase
    private let shareKnowledgeUseCase: ShareKnowledgeUseCase
    private let drawPlayerCardUseCase: DrawPlayerCardUseCase
    private let discardPlayerCardUseCase: DiscardPlayerCardUseCase
    private let drawInfectionCardUseCase: DrawInfectionCardUseCase
    private let setVirusCubeUseCase: SetVirusCubeUseCase
    private let removeVirusCubeUseCase: RemoveVirusCubeUseCase
    private let discoverCureUseCase: DiscoverCureUseCase
    private let saveGameStateUseCase: SaveGameStateUseCase

    private let userInputCoordinator: UserInputCoordinator

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        currentTurnRepository: CurrentTurnRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        playerRepository: PlayerRepository = .shared,
        playerCardDeckRepository: PlayerCardDeckRepository = .shared,
        infectionCardDeckRepository: InfectionCardDeckRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
        gameLogRepository: GameLogRepository = .shared,
        movePlayerUseCase: MovePlayerUseCase = MovePlayerUseCase(),
        buildResearchStationUseCase: BuildResearchStationUseCase = BuildResearchStationUseCase(),
        shareKnowledgeUseCase: ShareKnowledgeUseCase = ShareKnowledgeUseCase(),
        drawPlayerCardUseCase: DrawPlayerCardUseCase = DrawPlayerCardUseCase(),
        discardPlayerCardUseCase: DiscardPlayerCardUseCase = DiscardPlayerCardUseCase(),
        drawInfectionCardUseCase: DrawInfectionCardUseCase = DrawInfectionCardUseCase(),
        setVirusCubeUseCase: SetVirusCubeUseCase = SetVirusCubeUseCase(),
        removeVirusCubeUseCase: RemoveVirusCubeUseCase = RemoveVirusCubeUseCase(),
        discoverCureUseCase: DiscoverCureUseCase = DiscoverCureUseCase(),
        saveGameStateUseCase: SaveGameStateUseCase = SaveGameStateUseCase()
    ) {
        self.mapRepository = mapRepository
        self.currentTurnRepository = currentTurnRepository
        self.playerStateRepository = playerStateRepository
        self.playerRepository = playerRepository
        self.playerCardDeckRepository = playerCardDeckRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository
        self.cityStateRepository = cityStateRepository
        self.curesStateRepository = curesStateRepository
        self.gameLogRepository = gameLogRepository

        self.movePlayerUseCase = movePlayerUseCase
        self.buildResearchStationUseCase = buildResearchStationUseCase
        self.shareKnowledgeUseCase = shareKnowledgeUseCase
        self.drawPlayerCardUseCase = drawPlayerCardUseCase
        self.discardPlayerCardUseCase = discardPlayerCardUseCase
        self.drawInfectionCardUseCase = drawInfectionCardUseCase
        self.setVirusCubeUseCase = setVirusCubeUseCase
        self.removeVirusCubeUseCase = removeVirusCubeUseCase
        self.discoverCureUseCase = discoverCureUseCase
        self.saveGameStateUseCase = saveGameStateUseCase

        self.userInputCoordinator = .shared
        userInputCoordinator.onRequest = { [weak self] request in
            self?.userInputRequest = request
            self?.updateAlertStateWithUserInput(request)
        }

        subscribeToCurrentTurnChanges()
        subscribeToPlayerHandChanges()
        subscribeToCityStatesChanges()
        subscribeToCuresStateChanges()

        initialLoad()
    }

    // MARK: - Action

    func getCity(from cityID: String) -> City? {
        mapRepository.getCity(cityID: cityID)
    }

    // 調査基地がある都市を返却
    func researchStationCities() -> [City] {
        cityStateRepository.getResearchStationCityIDs()
            .compactMap {
                getCity(from: $0)
            }
    }

    // 手札の都市カードを返却
    func playerCityCard(of playerID: String) -> [City] {
        guard let handList = playerHandList?[playerID] else { return [] }
        return handList
            .filter { $0.type == .city }
            .compactMap{ getCity(from: $0.id) }
    }

    /// 手札上限の超過による破棄（ログに記録する）
    func discardExcessCard(of playerID: String, cardID: String) {
        discardPlayerCard(of: playerID, cardID: cardID)
        let card = PlayerCard(id: cardID)
        let name: String
        switch card.type {
        case .city:
            name = "都市カード (\(mapRepository.getCity(cityID: cardID)?.name ?? cardID)) "
        case .event:
            name = "イベントカード (\(Event.from(cardID)?.title ?? cardID)) "
        case .epidemic:
            name = "エピデミックカード"
        }
        gameLogRepository.addLog(log: GameLog(message: "\(playerID)が手札上限のため\(name)を捨てた", group: .player))
    }

    /// 手札枚数に数えないカード
    func extraCard(of playerID: String) -> PlayerCard? {
        guard let playerStates = playerStateRepository.load(),
              let playerState = playerStates[playerID],
              let extraCardID = playerState.extraCardID
        else { return nil }
        return PlayerCard(id: extraCardID)
    }

    /// 手札に表示するカード
    func displayCards(of playerID: String) -> [PlayerCard] {
        if let extraCard = extraCard(of: playerID) {
            return (playerHandList?[playerID] ?? []) + [extraCard]
        } else {
            return (playerHandList?[playerID] ?? [])
        }
    }

    // MARK: - Player Action
    /// 駆けつける
    func moveableAdjacentCities() -> [City] {
        guard let movedPlayerID = movedPlayerID(),
              let currentCityID = currentCities[movedPlayerID]?.id
        else { return [] }
        return mapRepository.getAdjacentCities(cityID: currentCityID)
    }

    func handleDriveFerry(to targetCityID: String) {
        guard let movedPlayerID = movedPlayerID() else { return }
        movePlayer(playerID: movedPlayerID, toCityID: targetCityID)
        nextPhase()
    }

    /// 直行便
    func canDirectFlight() -> Bool {
        guard let playerID = currentPlayer?.id else { return false }
        return playerCityCard(of: playerID).count > 0
    }

    func handleDirectFlight(to targetCityID: String) {
        guard let playerID = currentPlayer?.id,
              let movedPlayerID = movedPlayerID()
        else { return }
        discardPlayerCard(of: playerID, cardID: targetCityID)
        movePlayer(playerID: movedPlayerID, toCityID: targetCityID)
        nextPhase()
    }

    /// チャーター便
    func canCharterFlight() -> Bool {
        guard let playerID = currentPlayer?.id,
              let movedPlayerID = movedPlayerID(),
              let handList = playerHandList?[playerID],
              let currentCityID = currentCities[movedPlayerID]?.id
        else { return false }
        return handList.contains(where: { $0.id == currentCityID })
    }

    func handleCharterFlight(to targetCityID: String) {
        guard let playerID = currentPlayer?.id,
              let movedPlayerID = movedPlayerID(),
              let currentCityID = currentCities[movedPlayerID]?.id
        else { return }
        discardPlayerCard(of: playerID, cardID: currentCityID)
        movePlayer(playerID: movedPlayerID, toCityID: targetCityID)
        nextPhase()
    }

    /// シャトル便
    func canShuttleFlight() -> Bool {
        guard let movedPlayerID = movedPlayerID(),
              let currentCityID = currentCities[movedPlayerID]?.id,
              researchStationCities().count > 1
        else { return false }

        return researchStationCities().contains(where: { $0.id == currentCityID })
    }

    func flyableResearchStationCities() -> [City] {
        guard let movedPlayerID = movedPlayerID(),
              let currentCityID = currentCities[movedPlayerID]?.id
        else { return [] }
        return researchStationCities().filter { $0.id != currentCityID }
    }

    func handleShuttleFlight(to targetCityID: String) {
        guard let movedPlayerID = movedPlayerID() else { return }
        movePlayer(playerID: movedPlayerID, toCityID: targetCityID)
        nextPhase()
    }

    /// 調査基地の設置
    func canBuildResearchStation() -> Bool {
        guard let currentPlayer,
              let handList = playerHandList?[currentPlayer.id],
              let currentCityID = currentCities[currentPlayer.id]?.id,
              !researchStationCities().contains(where: { city in city.id == currentCityID })
        else { return false }
        return handList.contains(where: { $0.id == currentCityID }) ||
                currentPlayer.role == .operationsExpert
    }

    var needsRemoveResearchStation: Bool {
        researchStationCities().count >= 6
    }

    func handleBuildResearchStation(removeCityID: String?) {
        guard let currentPlayer,
              let currentCityID = currentCities[currentPlayer.id]?.id
        else { return }

        if currentPlayer.role != .operationsExpert {
            discardPlayerCard(of: currentPlayer.id, cardID: currentCityID)
        }
        buildResearchStationUseCase.execute(buildCityID: currentCityID, removeCityID: removeCityID)
        nextPhase()
    }

    /// 感染者の治療
    func removableDisease() -> [VirusColor] {
        guard let playerID = currentPlayer?.id,
              let currentCityID = currentCities[playerID]?.id,
              let cityStates,
              let state = cityStates[currentCityID]
        else { return [] }
        return state.cubes.compactMap { key, value in
            value > 0 ? key : nil
        }
    }

    func canTreatDisease() -> Bool {
        return !removableDisease().isEmpty
    }

    func handleTreatDisease(color: VirusColor) {
        guard let currentPlayer,
              let currentCityID = currentCities[currentPlayer.id]?.id
        else { return }
        removeVirusCubeUseCase.execute(player: currentPlayer, cityID: currentCityID, color: color, phase: .treatDisease)
        nextPhase()
    }

    /// 知識の共有
    func canShareKnowledge() -> Bool {
        !methodsShareKnowledge()
            .values
            .flatMap { $0.values }
            .allSatisfy(\.isEmpty)
    }

    func methodsShareKnowledge() -> [String: [ShareKnowledgeUseCase.MethodShareKnowledge: [String]]] {
        guard let players,
              let currentPlayer,
              let currentCityID = currentCities[currentPlayer.id]?.id
        else { return [:] }
        let otherPlayersIDs = players
            .filter { $0.id != currentPlayer.id }
            .map { $0.id }
        var shareableCard: [String: [ShareKnowledgeUseCase.MethodShareKnowledge: [String]]] = [:]
        for otherPlayerID in otherPlayersIDs {
            guard let otherPlayer = players.filter({ $0.id == otherPlayerID }).first else { continue }
            // 同じ都市にいないプレイヤーとは共有できない
            guard currentCities[otherPlayerID]?.id == currentCityID else { continue }

            shareableCard[otherPlayerID] = [.give: [], .take: []]
            // 渡せるカードの記録
            if currentPlayer.role == .researcher {
                shareableCard[otherPlayerID]![.give]! += playerCityCard(of: currentPlayer.id).compactMap { $0.id }
            } else {
                if playerCityCard(of: currentPlayer.id).contains(where: { $0.id == currentCityID }) {
                    shareableCard[otherPlayerID]?[.give]! += [currentCityID]
                }
            }
            // 受け取れるカードの記録
            if otherPlayer.role == .researcher {
                shareableCard[otherPlayerID]![.take]! += playerCityCard(of: otherPlayerID).compactMap { $0.id }
            } else {
                if playerCityCard(of: otherPlayerID).contains(where: { $0.id == currentCityID }) {
                    shareableCard[otherPlayerID]![.take]! += [currentCityID]
                }
            }
        }
        return shareableCard
    }

    func handleShareKnowledge(targetPlayerID: String, cityID: String, method: ShareKnowledgeUseCase.MethodShareKnowledge) {
        guard let playerID = currentPlayer?.id else { return }

        shareKnowledgeUseCase.execute(
            currentPlayerID: playerID,
            targetPlayerID: targetPlayerID,
            cityID: cityID,
            method: method
        )
        nextPhase()
    }

    /// 治療薬の発見
    func canDiscoverCure() -> Bool {
        guard let playerID = currentPlayer?.id,
              let currentCityID = currentCities[playerID]?.id
        else { return false }

        guard researchStationCities().contains(where: { $0.id == currentCityID }) else { return false }
        return !discoverableCureVirusColors().isEmpty
    }

    var requiredSameColorCardNum: Int? {
        guard let currentPlayer else { return nil }
        return currentPlayer.role == .scientist ? 4 : 5
    }

    func discardableCardForDiscoverCure() -> [PlayerCard] {
        guard let playerID = currentPlayer?.id,
              let handList = playerHandList?[playerID],
              let selectedDiscoverCureColor
        else { return [] }
        let cityCard = handList.filter { $0.type == .city }
        return cityCard.filter {
            getCity(from: $0.id)?.color == selectedDiscoverCureColor
        }
    }

    func discoverableCureVirusColors() -> [VirusColor] {
        guard let currentPlayer,
              let requiredCardNum = requiredSameColorCardNum
        else { return [] }
        var colorCount: [VirusColor: Int] = Dictionary(
            uniqueKeysWithValues: VirusColor.allCases.map { ($0, 0) }
        )
        for city in playerCityCard(of: currentPlayer.id) {
            colorCount[city.color]? += 1
        }
        return colorCount.compactMap { key, value in
            guard value >= requiredCardNum,
                  curesState?.getStatus(key) == .notDiscovered
            else { return nil }
            return key
        }
    }

    func discoverableCureVirusColorButtonTapped(color: VirusColor) {
        // sheetに表示する要素をあらかじめnilチェックする
        guard requiredSameColorCardNum != nil else { return }
        selectedDiscoverCureColor = color
        showsDiscoverCureSheet = true
    }

    func handleDiscoverCure(cityIDs: [String]) {
        guard let playerID = currentPlayer?.id,
              let selectedDiscoverCureColor
        else { return }

        for cityID in cityIDs {
            discardPlayerCard(of: playerID, cardID: cityID)
        }

        let gameStatus = discoverCureUseCase.execute(color: selectedDiscoverCureColor)
        guard gameStatus == .playing else { return }
        nextPhase()
    }

    /// アクション終了
    func finishActionButtonTapped() {
        showsFinishActionDialog = true
    }

    func confirmFinishAction() {
        currentTurnRepository.finishAction()
    }

    // MARK: - Player Card Draw
    func drawPlayerCardButtonTapped() {
        guard !isLoading,
              let playerID = currentPlayer?.id
        else { return }

        if canUseEventCardBeforeEpidemic {
            // イベントカードを使用するため連続エピデミックを中断した場合の再開フロー
            isLoading = true
            userInputCoordinator.respond(.confirmed)
        } else {
            // 通常のカードドロー
            Task {
                isLoading = true
                defer { isLoading = false }

                let gameStatus = await drawPlayerCardUseCase.execute(playerID: playerID)
                guard gameStatus == .playing else { return }

                nextPhase()

                if currentTurn?.isActiveOneQuietNight == true {
                    // 感染フェーズをスキップ
                    nextPhase()
                    gameLogRepository.addLog(log: GameLog(message: "静かな夜の発動により、感染フェーズをスキップした", group: .player))
                    currentTurnRepository.setOneQuietNightActive(false)
                }
            }
        }
    }

    // MARK: - Infection Card Draw
    func drawInfectionCardButtonTapped() {
        guard !isLoading else { return }

        Task {
            isLoading = true
            defer { isLoading = false }

            let gameStatus = await drawInfectionCardUseCase.execute()
            guard gameStatus == .playing else { return }

            nextPhase()
        }
    }

    // MARK: - Player Event
    /// ドロー中にイベントカードを使えるか。ドロー中は使用禁止だが、
    /// エピデミック解決中の人口回復の確認中だけ人口回復の使用を許可する
    private func canUseEventCard(event: Event) -> Bool {
        if !isLoading { return true }
        return event == .resilientPopulation && userInputRequest == .confirmResilientPopulation
    }

    /// 空輸
    func handleAirlift(movedPlayerID: String, to cityID: String, cardHolderID: String) {
        guard canUseEventCard(event: .airlift) else { return }
        movePlayer(playerID: movedPlayerID, toCityID: cityID)
        discardByUsingEventCard(event: .airlift, cardHolderID: cardHolderID)
    }

    /// 政府の援助
    func handleGovernmentGrant(buildCityID: String, removeCityID: String?, cardHolderID: String) {
        guard canUseEventCard(event: .governmentGrant) else { return }
        buildResearchStationUseCase.execute(buildCityID: buildCityID, removeCityID: removeCityID)
        discardByUsingEventCard(event: .governmentGrant, cardHolderID: cardHolderID)
    }

    /// 予測
    func forecastTopCities() -> [City] {
        let cardIDs = infectionCardDeckRepository.previewTopSixCards()
        return cardIDs.compactMap({ mapRepository.getCity(cityID: $0)} )
    }

    func handleForecast(topInfectionCards: [City], cardHolderID: String) {
        guard canUseEventCard(event: .forecast) else { return }
        let cardIDs = topInfectionCards.map({ $0.id })
        infectionCardDeckRepository.replaceTopSixCards(cardIDs: cardIDs)
        discardByUsingEventCard(event: .forecast, cardHolderID: cardHolderID)
    }

    /// 人口回復
    func removableCityFromDiscardPile() -> [City] {
        guard let discardPile = infectionCardDeckRepository.load()?.discardPile else { return [] }
        return discardPile.compactMap({ mapRepository.getCity(cityID: $0) })
    }

    func handleResilientPopulation(removeCityID: String, cardHolderID: String) {
        guard canUseEventCard(event: .resilientPopulation) else { return }
        infectionCardDeckRepository.removeFromDiscardPile(cardID: removeCityID)
        if let city = mapRepository.getCity(cityID: removeCityID) {
            gameLogRepository.addLog(log: GameLog(message: "\(city.name)の感染カードを捨て札から取り除いた", group: .player))
        }
        discardByUsingEventCard(event: .resilientPopulation, cardHolderID: cardHolderID)
        if userInputRequest == .confirmResilientPopulation {
            // エピデミック処理再開
            userInputCoordinator.respond(.confirmed)
            userInputRequest = nil
        }
    }

    /// 静かな夜
    func handleOneQuietNight(cardHolderID: String) {
        guard canUseEventCard(event: .oneQuietNight) else { return }
        guard let currentTurn,
              !currentTurn.isActiveOneQuietNight
        else { return }

        if currentTurn.phase == .infection {
            nextPhase()
        } else {
            currentTurnRepository.setOneQuietNightActive(true)
        }
        discardByUsingEventCard(event: .oneQuietNight, cardHolderID: cardHolderID)
    }

    /// イベントカード使用による除去の共通処理
    private func discardByUsingEventCard(event: Event, cardHolderID: String) {
        guard let players else { return }

        let cardID = "event_" + event.rawValue
        var isExtraCard = false

        for player in players {
            // イベントカードは1種類1枚しかないため、誰かが所持する特殊カードとIDが一致すれば、このカードは特殊カードである
            if extraCard(of: player.id)?.id == cardID {
                isExtraCard = true
                break
            }
        }

        if isExtraCard {
            useExtraCard(playerID: cardHolderID, cardID: cardID)
        } else {
            discardPlayerCard(of: cardHolderID, cardID: cardID)
        }
        gameLogRepository.addLog(log: GameLog(message: "\(cardHolderID)がイベントカード (\(event.title)) を使った", group: .player))
    }

    // MARK: - Player Skill

    func skillButtonTapped() {
        showsSkillDialog = true
    }

    /// 役職名横に!マークを表示するかどうか
    /// 通信司令員が他人を操作中や危機管理官が特殊イベントカードを保持している時にtrueを返す
    func ExclamationColorForRoleName(player: Player) -> Color? {
        switch player.role {
        case .dispatcher:
            guard let controlledPlayer = players?.filter({ $0.id == controlledPlayerID}).first else { return nil }
            return controlledPlayer.role.color
        case .contingencyPlanner:
            guard let playerStates = playerStateRepository.load(),
                  let playerState = playerStates[player.id]
            else { return nil }
            return playerState.extraCardID != nil ? .yellow : nil
        default:
            return nil
        }
    }

    /// 通信司令員
    func selectControlledPlayerID(id: String?) {
        controlledPlayerID = id
    }

    func destinationPlayersForDispatcherMove() -> [Player] {
        guard let currentPlayerId = currentPlayer?.id else { return [] }
        return (players ?? []).filter({
            $0.id != (controlledPlayerID ?? currentPlayerId)
        })
    }

    /// 他プレイヤーのいる都市まで任意のプレイヤーを移動させる
    func handleDispatcherMove(cityID: String) {
        guard let movedPlayerID = movedPlayerID() else { return }
        movePlayer(playerID: movedPlayerID, toCityID: cityID)
        nextPhase()
    }

    /// 危機管理官
    func retrievableEventCards() -> [PlayerCard] {
        let deck = playerCardDeckRepository.load()
        return deck?.discardPile
            .map { PlayerCard(id: $0) }
            .filter { $0.type == .event }
        ?? []
    }

    func retrieveEventCard(playerID: String, cardID: String) {
        // 保管できる場合のみ捨て札から除去し、アクションを消費する
        guard playerStateRepository.getExtraCardFromDiscardPile(playerID: playerID, cardID: cardID) else { return }
        playerCardDeckRepository.retrieveCard(cardID: cardID)
        if let event = Event.from(cardID) {
            gameLogRepository.addLog(log: GameLog(message: "\(playerID)がイベントカード (\(event.title)) を保管した", group: .player))
        }
        nextPhase()
    }

    /// 危機管理官が使用した特殊カードは捨て札に追加しない
    private func useExtraCard(playerID: String, cardID: String) {
        discardPlayerCardUseCase.execute(playerID: playerID, cardID: cardID, shouldAddDiscardPile: false)
        playerStateRepository.removeExtraCardFromDiscardPile(playerID: playerID, cardID: cardID)
    }

    /// 作戦エキスパート
    func canOperationsExpertMove() -> Bool {
        guard let currentPlayer,
              currentPlayer.role == .operationsExpert,
              playerCityCard(of: currentPlayer.id).count > 0,
              let currentCity = currentCities[currentPlayer.id],
              researchStationCities().contains(where: { city in city.id == currentCity.id }),
              currentTurn?.isExecutedOperationsExpertMove != true
        else { return false }
        return true
    }

    func handleOperationsExpertMove(discardID: String, toCityID: String) {
        guard let currentPlayer,
              currentPlayer.role == .operationsExpert
        else { return }

        discardPlayerCard(of: currentPlayer.id, cardID: discardID)
        movePlayer(playerID: currentPlayer.id, toCityID: toCityID)
        currentTurnRepository.setOperationsExpertMoveExecuted()
        nextPhase()
    }

    // MARK: - Private
    private func initialLoad() {
        currentTurn = currentTurnRepository.load()
        players = playerRepository.load()
        playerHandList = playerStateRepository.load()?
            .mapValues { playerState in
                playerState.hand.map {
                    PlayerCard(id: $0)
                }
            }
        cityStates = cityStateRepository.load()
        curesState = curesStateRepository.load()
    }

    private func nextPhase() {
        guard let players,
              let playerID = currentPlayer?.id
        else { return }

        switch currentTurn?.phase {
        case .infection:
            guard let index = players.firstIndex(where: { $0.id == playerID }) else { return }
            let nextPlayerID = players[(index + 1) % players.count].id
            currentTurnRepository.nextPhase(nextPlayerID: nextPlayerID)
            gameLogRepository.addLog(log: GameLog(message: "\(nextPlayerID)のターンになった", group: .player))

            // プレイヤー交代のタイミングで全てのキャッシュをセーブ
            saveGameStateUseCase.execute()
        default:
            currentTurnRepository.nextPhase()
        }
    }

    /// 移動アクションによって移動するプレイヤーIDを返す
    /// 通信司令員の場合、代わりにcontrolledPlayerが移動する
    private func movedPlayerID() -> String? {
        guard let currentPlayer else { return nil }
        switch currentPlayer.role {
        case .dispatcher:
            return controlledPlayerID ?? currentPlayer.id
        default:
            return currentPlayer.id
        }
    }

    /// プレイヤー移動の共通処理
    private func movePlayer(playerID: String, toCityID: String) {
        movePlayerUseCase.execute(playerID: playerID, cityID: toCityID)

        guard let players,
              let player = players.filter({ $0.id == playerID }).first
        else { return }
        // 衛生兵の移動時に自動でキューブを除去
        removeVirusCubeUseCase.execute(player: player, cityID: toCityID, phase: .move)
    }
    /// 手札から捨て、捨て札に追加
    private func discardPlayerCard(of playerID: String, cardID: String) {
        discardPlayerCardUseCase.execute(playerID: playerID, cardID: cardID)
    }


    /// カード枚数超過プレイヤーの検知
    private func checkPlayerCardNum() {
        guard let players else { return }
        playerHasExcessCard = Self.findPlayerWithExcessCard(players: players, handList: playerHandList)
    }


    private func updateAlertStateWithUserInput(_ request: UserInputCoordinator.UserInputRequest) {
        switch request {
        case .confirmResilientPopulation:
            alertState = AlertState(
                title: "度合いの増加の前に「人口回復」カードを使用しますか？",
                message: "イベントカードの使用後にエピデミックの処理が自動で再開されます",
                primaryButtonTitle: "使用する",
                secondaryButtonTitle: "使用しない",
                secondaryAction: { [weak self] in
                    // エピデミック処理再開
                    self?.userInputCoordinator.respond(.confirmed)
                    self?.userInputRequest = nil
                }
            )
        case .confirmAnyEventWhileTwoEpidemics:
            alertState = AlertState(
                title: "2つ目のエピデミックを解決する前に任意のイベントカードを使用しますか？",
                message: "使用するを選択しても、使用せずにエピデミックの解決を再開することが可能です",
                primaryButtonTitle: "使用する",
                primaryAction: { [weak self] in
                    self?.canUseEventCardBeforeEpidemic = true
                    // エピデミックを再開する導線を表示するために一度ローディングを解除する
                    self?.isLoading = false
                    self?.userInputRequest = nil
                },
                primaryRole: .confirm,
                secondaryButtonTitle: "使用しない",
                secondaryAction: { [weak self] in
                    // 2つ目のエピデミック処理開始
                    self?.userInputCoordinator.respond(.confirmed)
                    self?.userInputRequest = nil
                }
            )
        }
    }
}

// MARK: - Hand Limit

extension ActionBottomSheetViewModel {
    /// 手札が上限（7枚）を超えている最初のプレイヤーを返す。
    /// 手札データが取得できないプレイヤーは飛ばして、残りの検査を続ける
    static func findPlayerWithExcessCard(players: [Player], handList: [String: [PlayerCard]]?) -> Player? {
        for player in players {
            guard let hand = handList?[player.id] else { continue }
            if hand.count > 7 {
                return player
            }
        }
        return nil
    }
}
