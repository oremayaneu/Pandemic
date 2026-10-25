import Combine
import Foundation

final class OtherPlayersAreaViewModel: ObservableObject {
    // MARK: - State

    @Published var otherPlayersHand: [(id: String, hand: [PlayerCard])] = []

    // MARK: - Dependency

    private let currentTurnRepository: CurrentTurnRepository
    private let playerStateRepository: PlayerStateRepository

    // MARK: - Initialization

    init(
        currentTurnRepository: CurrentTurnRepository? = nil,
        playerStateRepository: PlayerStateRepository? = nil
    ) {
        self.currentTurnRepository = currentTurnRepository ?? CurrentTurnRepository()
        self.playerStateRepository = playerStateRepository ?? PlayerStateRepository()

        loadOtherPlayersHand()
    }

    // MARK: - Private

    private func loadOtherPlayersHand() {
        guard let currentTurn = currentTurnRepository.load(),
              let playerStates = playerStateRepository.load() else { return }

        otherPlayersHand = playerStates.filter { $0.key != currentTurn.currentPlayerId }
            .map { (id: $0.key, hand: $0.value.hand.map { PlayerCard(id: $0) }) }
    }
}
