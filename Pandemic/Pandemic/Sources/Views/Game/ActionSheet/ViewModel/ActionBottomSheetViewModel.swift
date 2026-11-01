import Combine
import Foundation

final class ActionBottomSheetViewModel: ObservableObject {
    // MARK: - State

    @Published var currentTurn: CurrentTurn?
    @Published var playerHandList: [String: [PlayerCard]]?

    // MARK: - Property

    var players: [Player]?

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

    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let currentTurnRepository: CurrentTurnRepository
    private let playerStateRepository: PlayerStateRepository
    private let playerRepository: PlayerRepository

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        currentTurnRepository: CurrentTurnRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        playerRepository: PlayerRepository = .shared,
    ) {
        self.mapRepository = mapRepository
        self.currentTurnRepository = currentTurnRepository
        self.playerStateRepository = playerStateRepository
        self.playerRepository = playerRepository

        subscribeToCurrentTurnChanges()
        subscribeToPlayerHandChanges()

        loadPlayerInfo()
    }

    // MARK: - Action

    func finishActionTapped() {
        currentTurnRepository.finishAction()
    }

    func playerAdjacentCities(_ playerID: String) -> [City] {
        guard let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId else { return [] }
        return mapRepository.getAdjacentCities(cityID: currentCityID)
    }

    /// 駆けつける
    func handleDriveFerry(to targetCityID: String?) {
        guard let playerID = currentTurn?.currentPlayerId,
              let targetCityID
        else { return }
        playerStateRepository.movePlayer(playerID: playerID, toCityID: targetCityID)
        currentTurnRepository.nextPhase()
    }

    // MARK: - Private

    private func loadPlayerInfo() {
        currentTurn = currentTurnRepository.load()
        players = playerRepository.load()
        playerHandList = playerStateRepository.load()?
            .mapValues { playerState in
                playerState.hand.map {
                    PlayerCard(id: $0)
                }
            }
    }
}
