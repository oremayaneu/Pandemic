import Combine
import Foundation

final class PlayerActionAreaViewModel: ObservableObject {
    // MARK: - State

    @Published var currentPlayerName: String = ""
    @Published var currentPlayerRole: String = ""
    @Published var actionCount: Int = 1
    @Published var currentPlayerHand: [PlayerCard] = []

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

        loadCurrentPlayerInfo()
    }

    // MARK: - Action

    func finishActionPhase() {
        // TODO: アクション終了処理
    }

    // MARK: - Private

    private func loadCurrentPlayerInfo() {
        guard let currentTurn = currentTurnRepository.load(),
              let players = playerRepository.load(),
              let playerStates = playerStateRepository.load() else { return }

        currentPlayerName = currentTurn.currentPlayerId
        actionCount = currentTurn.actionCount

        if let player = players.first(where: { $0.id == currentTurn.currentPlayerId }) {
            currentPlayerRole = player.role.displayName
        }

        if let playerState = playerStates[currentTurn.currentPlayerId] {
            currentPlayerHand = playerState.hand.map { cardId in
                PlayerCard(id: cardId)
            }
        }
    }
}
