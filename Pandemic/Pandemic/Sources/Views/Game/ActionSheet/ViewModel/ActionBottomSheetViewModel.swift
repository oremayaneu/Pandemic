import Combine
import Foundation

final class ActionBottomSheetViewModel: ObservableObject {
    // MARK: - State

    @Published var currentTurn: CurrentTurn?
    @Published var playerHandList: [String: [PlayerCard]]?
    @Published var cityStates: [String: CityState]?
    @Published var showsRemoveResearchStationDialog: Bool = false
    @Published var showsFinishActionDialog: Bool = false
    // TODO: 通信指令が他のコマを動かす際の被動作プレイヤー controlledPlayerID = nil

    // MARK: - Property

    var players: [Player]?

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
            .assign(to: &$playerHandList)
    }

    private func subscribeToCityStatesChanges() {
        cityStateRepository.statePublisher
            .compactMap { $0 }
            .assign(to: &$cityStates)
    }

    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let currentTurnRepository: CurrentTurnRepository
    private let playerStateRepository: PlayerStateRepository
    private let playerRepository: PlayerRepository
    private let cityStateRepository: CityStateRepository

    private let discardPlayerCardUseCase: DiscardPlayerCardUseCase
    private let removeVirusCubeUseCase: RemoveVirusCubeUseCase

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        currentTurnRepository: CurrentTurnRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        playerRepository: PlayerRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        discardPlayerCardUseCase: DiscardPlayerCardUseCase = DiscardPlayerCardUseCase(),
        removeVirusCubeUseCase: RemoveVirusCubeUseCase = RemoveVirusCubeUseCase()
    ) {
        self.mapRepository = mapRepository
        self.currentTurnRepository = currentTurnRepository
        self.playerStateRepository = playerStateRepository
        self.playerRepository = playerRepository
        self.cityStateRepository = cityStateRepository

        self.discardPlayerCardUseCase = discardPlayerCardUseCase
        self.removeVirusCubeUseCase = removeVirusCubeUseCase

        subscribeToCurrentTurnChanges()
        subscribeToPlayerHandChanges()
        subscribeToCityStatesChanges()

        initialLoad()
    }

    // MARK: - Action

    // 調査基地がある都市を返却
    func researchStationCities() -> [City] {
        cityStateRepository.getResearchStationCityIDs()
            .compactMap {
                mapRepository.getCity(cityID: $0)
            }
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
            .compactMap{ mapRepository.getCity(cityID: $0.id) }
    }

    /// 駆けつける
    func handleDriveFerry(to targetCityID: String) {
        guard let playerID = currentTurn?.currentPlayerId else { return }
        playerStateRepository.movePlayer(playerID: playerID, toCityID: targetCityID)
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
        playerStateRepository.movePlayer(playerID: playerID, toCityID: targetCityID)
        discardPlayerCardUseCase.execute(playerID: playerID, cardID: targetCityID)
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
        playerStateRepository.movePlayer(playerID: playerID, toCityID: targetCityID)
        discardPlayerCardUseCase.execute(playerID: playerID, cardID: currentCityID)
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
        playerStateRepository.movePlayer(playerID: playerID, toCityID: targetCityID)
        currentTurnRepository.nextPhase()
    }

    /// 調査基地の設置
    func canBuildResearchStation() -> Bool {
        guard let playerID = currentTurn?.currentPlayerId,
              let handList = playerHandList?[playerID],
              let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId
        else { return false }
        return handList.contains(where: { $0.id == currentCityID })
    }

    func buildResearchStationTapped() {
        if researchStationCities().count < 6 {
            handleBuildResearchStation()
        } else {
            showsRemoveResearchStationDialog = true
        }
    }

    func removeResearchStationCityTapped(from cityID: String) {
        handleBuildResearchStation(from: cityID)
    }

    private func handleBuildResearchStation(from removeCityID: String? = nil) {
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId
        else { return }
        cityStateRepository.buildResearchStation(buildCityID: currentCityID, removeCityID: removeCityID)
        discardPlayerCardUseCase.execute(playerID: playerID, cardID: currentCityID)
        currentTurnRepository.nextPhase()
    }

    /// 感染者の治療
    func removableDisease() -> [VirusColor] {
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId,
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
        guard let playerID = currentTurn?.currentPlayerId,
              let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId
        else { return }
        removeVirusCubeUseCase.execute(playerID: playerID, cityID: currentCityID, color: color, phase: .treatDisease)
        currentTurnRepository.nextPhase()
    }

    /// アクション終了
    func finishActionButtonTapped() {
        showsFinishActionDialog = true
    }

    func finishActionGo() {
        currentTurnRepository.finishAction()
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
    }
}
