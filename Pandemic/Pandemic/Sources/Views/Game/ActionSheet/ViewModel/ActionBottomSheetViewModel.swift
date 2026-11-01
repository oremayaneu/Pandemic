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

    private let currentTurnRepository: CurrentTurnRepository
    private let playerStateRepository: PlayerStateRepository
    private let playerRepository: PlayerRepository

    // MARK: - Initialization

    init(
        currentTurnRepository: CurrentTurnRepository? = nil,
        playerStateRepository: PlayerStateRepository? = nil,
        playerRepository: PlayerRepository? = nil,
    ) {
        self.currentTurnRepository = currentTurnRepository ?? CurrentTurnRepository()
        self.playerStateRepository = playerStateRepository ?? PlayerStateRepository()
        self.playerRepository = playerRepository ?? PlayerRepository()

        subscribeToCurrentTurnChanges()
        subscribeToPlayerHandChanges()

        loadPlayerInfo()
    }

    // MARK: - Action

    func isValidPlayerAction(_ action: PlayerAction) -> Bool {
        false
    }

    func playerActionTapped(_ action: PlayerAction, sourcePlayerID: String, targetPlayerID: String? = nil) {
        currentTurnRepository.nextPhase()
    }

    func finishActionTapped() {
        currentTurnRepository.finishAction()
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
