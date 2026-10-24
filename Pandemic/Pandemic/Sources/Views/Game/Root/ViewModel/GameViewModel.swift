import Combine
import Foundation
import SwiftUI

class GameViewModel: ObservableObject {
    // MARK: - State

    @Published var showPlayerInfo: Bool = false
    @Published var showExitConfirmation: Bool = false
    @Published var currentPlayer: Player?
    @Published var phase: Phase = .action

    // MARK: - Publisher

    private func subscribeToCurrentTurnChanges() {
        currentTurnRepository.statePublisher
            .compactMap { $0?.currentPlayerId }
            .flatMap { [weak self] currentPlayerId -> AnyPublisher<Player?, Never> in
                guard let self else { return Just(nil).eraseToAnyPublisher() }
                return self.playerRepository.statePublisher
                    .compactMap { players -> Player? in
                        players?.first { $0.id == currentPlayerId }
                    }
                    .eraseToAnyPublisher()
            }
            .assign(to: &$currentPlayer)
    }

    private func subscribeToPhaseChanges() {
        currentTurnRepository.statePublisher
            .compactMap { $0?.phase }
            .assign(to: &$phase)
    }

    // MARK: - Dependency

    private let currentTurnRepository: CurrentTurnRepository
    private let playerRepository: PlayerRepository

    // MARK: - Initialization

    init(
        currentTurnRepository: CurrentTurnRepository? = nil,
        playerRepository: PlayerRepository? = nil
    ) {
        self.currentTurnRepository = currentTurnRepository ?? CurrentTurnRepository()
        self.playerRepository = playerRepository ?? PlayerRepository()

        if let loaded = self.currentTurnRepository.load() {
            if let players = self.playerRepository.load() {
                currentPlayer = players.first { $0.id == loaded.currentPlayerId }
            }
        }

        subscribeToCurrentTurnChanges()
        subscribeToPhaseChanges()
    }
}
