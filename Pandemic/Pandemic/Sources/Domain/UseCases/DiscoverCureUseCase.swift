import SwiftUI

final class DiscoverCureUseCase {
    // MARK: - Dependency

    private let playerRepository: PlayerRepository
    private let playerStateRepository: PlayerStateRepository
    private let cityStateRepository: CityStateRepository
    private let curesStateRepository: CuresStateRepository
    private let gameLogRepository: GameLogRepository

    private let removeVirusCubeUseCase: RemoveVirusCubeUseCase

    // MARK: - Initialization

    init(
        playerRepository: PlayerRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
        gameLogRepository: GameLogRepository = .shared,
        removeVirusCubeUseCase: RemoveVirusCubeUseCase = RemoveVirusCubeUseCase()
    ) {
        self.playerRepository = playerRepository
        self.playerStateRepository = playerStateRepository
        self.cityStateRepository = cityStateRepository
        self.curesStateRepository = curesStateRepository
        self.gameLogRepository = gameLogRepository

        self.removeVirusCubeUseCase = removeVirusCubeUseCase
    }

    // MARK: - Execute
    /// 治療薬を発見し、勝利条件の判定を行う
    func execute(color: VirusColor) {
        // キューブがなければ根絶
        guard let cityStates = cityStateRepository.load() else { return }
        var usedCubes = 0
        for cityState in cityStates.values {
            usedCubes += cityState.cubes[color] ?? 0
        }
        if usedCubes == 0 {
            curesStateRepository.eradicateCure(of: color)
        } else {
            curesStateRepository.discoverCure(of: color)
        }

        let gameLog = GameLog(message: "治療薬 (\(color)) を発見した", group: .player)
        gameLogRepository.addLog(log: gameLog)

        autoRemoveVirusCubeByMedic()

        if curesStateRepository.isAllDiscovered {
            // 勝利
            NotificationCenter.default.post(
                name: Notification.Name("GameSet"),
                object: self,
                userInfo: ["status": GameStatus.won, "reason": "治療薬を全て発見した"]
            )
        }
    }

    // MARK: - Private

    /// 衛生兵の現在地のキューブを自動除去する
    private func autoRemoveVirusCubeByMedic() {
        guard let players: [Player] = playerRepository.load(),
              let medicPlayer = players.filter({ $0.role == .medic }).first,
              let playerState: PlayerState = playerStateRepository.getPlayerState(from: medicPlayer.id)
        else { return }

        removeVirusCubeUseCase.execute(player: medicPlayer, cityID: playerState.currentCityId, phase: .discoverCure)
    }
}
