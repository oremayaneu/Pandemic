import Combine
import Foundation

final class ActionBottomSheetViewModel: ObservableObject {
    // MARK: - Enum

    enum MethodShareKnowledge: String {
        case give = "渡す"
        case take = "受け取る"
    }

    // MARK: - State

    @Published var currentTurn: CurrentTurn?
    @Published var playerHandList: [String: [PlayerCard]]?
    @Published var cityStates: [String: CityState]?
    @Published var curesState: CuresState?
    @Published var playerHasExcessCard: Player?
    @Published var showsDiscoverCureSheet: Bool = false
    @Published var selectedDiscoverCureColor: VirusColor?
    @Published var selectedDiscardCardIDsForDiscoverCure: [String] = []
    @Published var showsFinishActionDialog: Bool = false
    @Published var showsSkillDialog: Bool = false
    // TODO: 通信指令が他のコマを動かす際の被動作プレイヤー controlledPlayerID = nil

    // MARK: - Property

    var players: [Player]?

    var currentPlayer: Player? {
        guard let playerID = currentTurn?.currentPlayerId else { return nil }
        return playerRepository.getPlayer(id: playerID)
    }

    var allCities: [City] {
        mapRepository.getAllCities()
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
    private let cityStateRepository: CityStateRepository
    private let curesStateRepository: CuresStateRepository

    private let drawPlayerCardUseCase: DrawPlayerCardUseCase
    private let discardPlayerCardUseCase: DiscardPlayerCardUseCase
    private let drawInfectionCardUseCase: DrawInfectionCardUseCase
    private let setVirusCubeUseCase: SetVirusCubeUseCase
    private let removeVirusCubeUseCase: RemoveVirusCubeUseCase
    private let saveGameStateUseCase: SaveGameStateUseCase

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        currentTurnRepository: CurrentTurnRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        playerRepository: PlayerRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
        drawPlayerCardUseCase: DrawPlayerCardUseCase = DrawPlayerCardUseCase(),
        discardPlayerCardUseCase: DiscardPlayerCardUseCase = DiscardPlayerCardUseCase(),
        drawInfectionCardUseCase: DrawInfectionCardUseCase = DrawInfectionCardUseCase(),
        setVirusCubeUseCase: SetVirusCubeUseCase = SetVirusCubeUseCase(),
        removeVirusCubeUseCase: RemoveVirusCubeUseCase = RemoveVirusCubeUseCase(),
        saveGameStateUseCase: SaveGameStateUseCase = SaveGameStateUseCase()
    ) {
        self.mapRepository = mapRepository
        self.currentTurnRepository = currentTurnRepository
        self.playerStateRepository = playerStateRepository
        self.playerRepository = playerRepository
        self.cityStateRepository = cityStateRepository
        self.curesStateRepository = curesStateRepository

        self.drawPlayerCardUseCase = drawPlayerCardUseCase
        self.discardPlayerCardUseCase = discardPlayerCardUseCase
        self.drawInfectionCardUseCase = drawInfectionCardUseCase
        self.setVirusCubeUseCase = setVirusCubeUseCase
        self.removeVirusCubeUseCase = removeVirusCubeUseCase
        self.saveGameStateUseCase = saveGameStateUseCase

        subscribeToCurrentTurnChanges()
        subscribeToPlayerHandChanges()
        subscribeToCityStatesChanges()
        subscribeToCuresStateChanges()

        initialLoad()
    }

    // MARK: - Common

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

    // 現在地を返却
    func currentCity(of playerID: String) -> City? {
        guard let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId else { return nil }
        return getCity(from: currentCityID)
    }

    // 現在地の隣接都市を返却
    func adjacentCities() -> [City] {
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId
        else { return [] }
        return mapRepository.getAdjacentCities(cityID: currentCityID)
    }

    // 手札の都市カードを返却
    func playerCityCard(of playerID: String) -> [City] {
        guard let handList = playerHandList?[playerID] else { return [] }
        return handList
            .filter { $0.type == .city }
            .compactMap{ getCity(from: $0.id) }
    }

    func discardPlayerCard(of playerID: String, cardID: String) {
        discardPlayerCardUseCase.execute(playerID: playerID, cardID: cardID)
    }

    // MARK: - Player Action
    /// 駆けつける
    func handleDriveFerry(to targetCityID: String) {
        guard let playerID = currentTurn?.currentPlayerId else { return }
        movePlayer(playerID: playerID, toCityID: targetCityID)
        currentTurnRepository.nextPhase()
    }

    /// 直行便
    func canDirectFlight() -> Bool {
        guard let playerID = currentTurn?.currentPlayerId,
              let handList = playerHandList?[playerID]
        else { return false }
        return !handList
            .filter { $0.type == .city }
            .isEmpty
    }

    func handleDirectFlight(to targetCityID: String) {
        guard let playerID = currentTurn?.currentPlayerId else { return }
        discardPlayerCard(of: playerID, cardID: targetCityID)
        movePlayer(playerID: playerID, toCityID: targetCityID)
        currentTurnRepository.nextPhase()
    }

    /// チャーター便
    func canCharterFlight() -> Bool {
        guard let playerID = currentTurn?.currentPlayerId,
              let handList = playerHandList?[playerID],
              let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId
        else { return false }
        return handList.contains(where: { $0.id == currentCityID })
    }

    func handleCharterFlight(to targetCityID: String) {
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId
        else { return }
        discardPlayerCard(of: playerID, cardID: currentCityID)
        movePlayer(playerID: playerID, toCityID: targetCityID)
        currentTurnRepository.nextPhase()
    }

    /// シャトル便
    func canShuttleFlight() -> Bool {
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId,
              researchStationCities().count > 1
        else { return false }

        return researchStationCities().contains(where: { $0.id == currentCityID })
    }

    func flyableResearchStationCities() -> [City] {
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId
        else { return [] }
        return researchStationCities().filter { $0.id != currentCityID }
    }

    func handleShuttleFlight(to targetCityID: String) {
        guard let playerID = currentTurn?.currentPlayerId else { return }
        movePlayer(playerID: playerID, toCityID: targetCityID)
        currentTurnRepository.nextPhase()
    }

    /// 調査基地の設置
    func canBuildResearchStation() -> Bool {
        guard let playerID = currentTurn?.currentPlayerId,
              let handList = playerHandList?[playerID],
              let currentCityID = currentCity(of: playerID)?.id
        else { return false }
        return handList.contains(where: { $0.id == currentCityID })
    }

    var needsRemoveResearchStation: Bool {
        researchStationCities().count >= 6
    }

    func handleBuildResearchStation(from removeCityID: String? = nil) {
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = currentCity(of: playerID)?.id
        else { return }
        cityStateRepository.buildResearchStation(buildCityID: currentCityID, removeCityID: removeCityID)
        discardPlayerCard(of: playerID, cardID: currentCityID)
        currentTurnRepository.nextPhase()
    }

    /// 感染者の治療
    func removableDisease() -> [VirusColor] {
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = currentCity(of: playerID)?.id,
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
              let currentCityID = currentCity(of: currentPlayer.id)?.id
        else { return }
        removeVirusCubeUseCase.execute(player: currentPlayer, cityID: currentCityID, color: color, phase: .treatDisease)
        currentTurnRepository.nextPhase()
    }

    /// 知識の共有
    func canShareKnowledge() -> Bool {
        !methodsShareKnowledge()
            .values
            .flatMap { $0.values }
            .allSatisfy(\.isEmpty)
    }

    func methodsShareKnowledge() -> [String: [MethodShareKnowledge: [String]]] {
        guard let players,
              let currentPlayer,
              let currentCityID = currentCity(of: currentPlayer.id)?.id
        else { return [:] }
        let otherPlayersIDs = players
            .filter { $0.id != currentPlayer.id }
            .map { $0.id }
        var shareableCard: [String: [MethodShareKnowledge: [String]]] = [:]
        for otherPlayerID in otherPlayersIDs {
            guard let otherPlayer = players.filter({ $0.id == otherPlayerID }).first else { continue }
            // 同じ都市にいないプレイヤーとは共有できない
            guard currentCity(of: otherPlayerID)?.id == currentCityID else { continue }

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

    func handleShareKnowledge(targetPlayerID: String, cityID: String, method: MethodShareKnowledge) {
        guard let currentPlayer else { return }
        switch method {
        case .give:
            playerStateRepository.giveCard(from: currentPlayer.id, to: targetPlayerID, cardID: cityID)
        case .take:
            playerStateRepository.giveCard(from: targetPlayerID, to: currentPlayer.id, cardID: cityID)
        }
        currentTurnRepository.nextPhase()
    }

    /// 治療薬の発見
    func canDiscoverCure() -> Bool {
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = currentCity(of: playerID)?.id
        else { return false }

        guard researchStationCities().contains(where: { $0.id == currentCityID }) else { return false }
        return !discoverableCureVirusColors().isEmpty
    }

    var requiredSameColorCardNum: Int? {
        guard let currentPlayer else { return nil }
        return currentPlayer.role == .scientist ? 4 : 5
    }

    func discardableCardForDiscoverCure() -> [PlayerCard] {
        guard let playerID = currentTurn?.currentPlayerId,
              let handList = playerHandList?[playerID],
              let selectedDiscoverCureColor
        else { return [] }
        let cityCard = handList.filter { $0.type == .city }
        return cityCard.filter {
            getCity(from: $0.id)?.color == selectedDiscoverCureColor
        }
    }

    func selectDiscardCardForDiscoverCure(id: String) {
        if selectedDiscardCardIDsForDiscoverCure.contains(id) {
            selectedDiscardCardIDsForDiscoverCure.removeAll(where: {
                $0 == id
            })
        } else {
            selectedDiscardCardIDsForDiscoverCure += [id]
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
        selectedDiscardCardIDsForDiscoverCure = []
        showsDiscoverCureSheet = true
    }

    var canConfirmDiscoverCure: Bool {
        selectedDiscardCardIDsForDiscoverCure.count == requiredSameColorCardNum
    }

    func handleDiscoverCure() {
        guard let playerID = currentTurn?.currentPlayerId,
              let selectedDiscoverCureColor
        else { return }

        for cardID in selectedDiscardCardIDsForDiscoverCure {
            discardPlayerCard(of: playerID, cardID: cardID)
        }

        // キューブがなければ根絶
        guard let cityStates = cityStateRepository.load() else { return }
        var usedCubes = 0
        for cityState in cityStates.values {
            usedCubes += cityState.cubes[selectedDiscoverCureColor] ?? 0
        }
        if usedCubes == 0 {
            curesStateRepository.eradicateCure(of: selectedDiscoverCureColor)
        } else {
            curesStateRepository.discoverCure(of: selectedDiscoverCureColor)
        }
        currentTurnRepository.nextPhase()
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
        guard let playerID = currentTurn?.currentPlayerId else { return }
        Task {
            await drawPlayerCardUseCase.execute(playerID: playerID)
            await drawPlayerCardUseCase.execute(playerID: playerID)
        }
        currentTurnRepository.nextPhase()
    }

    // MARK: - Infection Card Draw
    func drawInfectionCardButtonTapped() {
        guard let players,
              let playerID = currentTurn?.currentPlayerId
        else { return }

        Task {
            await drawInfectionCardUseCase.execute()
        }
        if let index = players.firstIndex(where: { $0.id == playerID }) {
            currentTurnRepository.nextPhase(nextPlayerID: players[(index + 1) % players.count].id)
        }
        // プレイヤー交代のタイミングで全てのキャッシュをセーブ
        saveGameStateUseCase.execute()
    }

    // MARK: - Player Event
    /// 空輸
    func handleAirlift(of playerID: String, to cityID: String) {
    }

    /// 政府の援助
    func handleGovernmentGrant() {
    }

    /// 予測
    func handleForecast() {
    }

    /// 人口回復
    func handleResilientPopulation() {
    }

    /// 静かな夜
    func handleOneQuietNight() {
    }

    // MARK: - Player Skill

    func skillButtonTapped() {
        showsSkillDialog = true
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

    /// プレイヤー移動の共通処理
    private func movePlayer(playerID: String, toCityID: String) {
        playerStateRepository.movePlayer(playerID: playerID, toCityID: toCityID)
        guard let players,
              let player = players.filter({ $0.id == playerID }).first
        else { return }
        // 衛生兵の移動時に自動でキューブを除去
        removeVirusCubeUseCase.execute(player: player, cityID: toCityID, phase: .move)
    }

    /// カード枚数超過プレイヤーの検知
    private func checkPlayerCardNum() {
        guard let players else { return }
        playerHasExcessCard = nil
        for player in players {
            guard let handList = playerHandList?[player.id] else { return }
            if handList.count > 7 {
                playerHasExcessCard = player
                break
            }
        }
    }
}
