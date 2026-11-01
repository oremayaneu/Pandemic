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
        mapRepository: MapRepository? = nil,
        currentTurnRepository: CurrentTurnRepository? = nil,
        playerStateRepository: PlayerStateRepository = .shared,
        playerRepository: PlayerRepository? = nil,
    ) {
        self.mapRepository = mapRepository ?? MapRepository()
        self.currentTurnRepository = currentTurnRepository ?? CurrentTurnRepository()
        self.playerStateRepository = playerStateRepository
        self.playerRepository = playerRepository ?? PlayerRepository()

        subscribeToCurrentTurnChanges()
        subscribeToPlayerHandChanges()

        loadPlayerInfo()
    }

    // MARK: - Action

    func isValidPlayerAction(_ action: PlayerAction) -> Bool {
        false
    }

    func playerActionTapped(_ action: PlayerAction, sourcePlayerID: String, targetPlayerID: String? = nil, targetCityID: String? = nil) {
        switch action {
        case .driveFerry:
            handleDriveFerry(targetPlayerID: targetPlayerID, targetCityID: targetCityID)
        default:
            break
        }

        currentTurnRepository.nextPhase()
    }

    func finishActionTapped() {
        currentTurnRepository.finishAction()
    }

    func playerAdjacentCities(_ playerID: String) -> [City] {
        guard let currentCityID = playerStateRepository.load()?[playerID]?.currentCityId else { return [] }
        return mapRepository.getAdjacentCities(cityID: currentCityID)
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

    private func handleDriveFerry(targetPlayerID: String?, targetCityID: String?) {
        guard let targetPlayerID,
              let targetCityID
        else { return }
        playerStateRepository.movePlayer(targetPlayerID: targetPlayerID, targetCityID: targetCityID)
    }
}
