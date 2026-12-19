import SwiftUI

final class DiscoverCureUseCase {
    // MARK: - Dependency

    private let playerRepository: PlayerRepository
    private let playerStateRepository: PlayerStateRepository
    private let cityStateRepository: CityStateRepository
    private let curesStateRepository: CuresStateRepository
    private let gameLogRepository: GameLogRepository

    private let removeVirusCubeUseCase: RemoveVirusCubeUseCase
    private let checkGameStatusUseCase: CheckGameStatusUseCase

    // MARK: - Initialization

    init(
        playerRepository: PlayerRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
        gameLogRepository: GameLogRepository = .shared,
        removeVirusCubeUseCase: RemoveVirusCubeUseCase = RemoveVirusCubeUseCase(),
        checkGameStatusUseCase: CheckGameStatusUseCase = CheckGameStatusUseCase()
    ) {
        self.playerRepository = playerRepository
        self.playerStateRepository = playerStateRepository
        self.cityStateRepository = cityStateRepository
        self.curesStateRepository = curesStateRepository
        self.gameLogRepository = gameLogRepository

        self.removeVirusCubeUseCase = removeVirusCubeUseCase
        self.checkGameStatusUseCase = checkGameStatusUseCase
    }

    // MARK: - Execute
    /// 治療薬を発見し、勝利条件の判定を行う
    /// - Returns: 勝利条件の判定結果。勝利時は `.won` を返す
    @discardableResult
    func execute(color: VirusColor) -> GameStatus {
        // キューブがなければ根絶
        guard let cityStates = cityStateRepository.load() else { return .playing }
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

        if usedCubes == 0 {
            let eradicateLog = GameLog(message: "ウイルス (\(color)) を根絶した", group: .player)
            gameLogRepository.addLog(log: eradicateLog)
        }

        autoRemoveVirusCubeByMedic()

        return checkGameStatusUseCase.execute(context: .afterCureDiscovery)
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
