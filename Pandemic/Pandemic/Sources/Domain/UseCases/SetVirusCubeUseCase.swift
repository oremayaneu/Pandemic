final class SetVirusCubeUseCase {
    // MARK: - Property

    // 探索済みのcityID
    var outbreakHistoryCityIDs: [String] = []
    // 保護されるcityIDs
    var protectCityIDs: [String] = []
    // ゲーム状態
    var gameStatus: GameStatus = .playing

    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let playerRepository: PlayerRepository
    private let playerStateRepository: PlayerStateRepository
    private let cityStateRepository: CityStateRepository
    private let curesStateRepository: CuresStateRepository
    private let outbreakStateRepository: OutbreakStateRepository
    private let gameLogRepository: GameLogRepository

    private let checkGameStatusUseCase: CheckGameStatusUseCase

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        playerRepository: PlayerRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
        outbreakStateRepository: OutbreakStateRepository = .shared,
        gameLogRepository: GameLogRepository = .shared,
        checkGameStatusUseCase: CheckGameStatusUseCase = CheckGameStatusUseCase()
    ) {
        self.mapRepository = mapRepository
        self.playerRepository = playerRepository
        self.playerStateRepository = playerStateRepository
        self.cityStateRepository = cityStateRepository
        self.curesStateRepository = curesStateRepository
        self.outbreakStateRepository = outbreakStateRepository
        self.gameLogRepository = gameLogRepository
        self.checkGameStatusUseCase = checkGameStatusUseCase
    }

    // MARK: - Execute
    /// 指定のcityIDにキューブを設置
    /// outbreak発生した都市を記録し、キューブ配置を繰り返す
    func execute(cityID: String, color: VirusColor, num: Int) async -> GameStatus {
        gameStatus = .playing
        outbreakHistoryCityIDs = []
        protectCityIDs = []

        // 根絶色ならキューブ配置を実行しない
        guard let curesState = curesStateRepository.load(),
              curesState.getStatus(color) != .eradicated
        else { return gameStatus }

        // 保護エリアの算出
        computeProtectArea(color: color)

        // ループ処理
        await setVirusCubeInAdjacentCity(cityID: cityID, color: color, num: num)
        return gameStatus
    }

    // MARK: - Private

    private func computeProtectArea(color: VirusColor) {
        guard let playerState = playerStateRepository.load() else { return }
        for (id, state) in playerState {
            switch playerRepository.getPlayer(id: id)?.role {
            case .quarantineSpecialist:
                // 検疫官の場合は、現在地と隣接都市のキューブ配置とアウトブレイクを回避
                protectCityIDs += [state.currentCityId]
                protectCityIDs += mapRepository.getAdjacentCities(cityID: state.currentCityId).map { $0.id }
            case .medic:
                // 衛生兵かつcolorの治療薬発見済みの場合は、現在地のキューブ配置とアウトブレイクを回避
                guard let curesState = curesStateRepository.load(),
                      curesState.getStatus(color) != .notDiscovered
                else { break }
                protectCityIDs += [state.currentCityId]
            default:
                break
            }
        }
    }

    private func setVirusCubeInAdjacentCity(cityID: String, color: VirusColor, num: Int = 1) async {
        // 保護エリアの処理をスキップ
        guard !protectCityIDs.contains(cityID),
              !outbreakHistoryCityIDs.contains(cityID)
        else { return }
        // 1ループ目の処理前判定 & 以降のループ処理を中止するためのguard
        gameStatus = checkGameStatusUseCase.execute(context: .afterOutbreak, needsNotification: false)
        guard gameStatus == .playing else { return }
        gameStatus = checkGameStatusUseCase.execute(context: .afterCubePlacement, needsNotification: false)
        guard gameStatus == .playing else { return }

        let isOutBreaking = cityStateRepository.setVirusCube(in: cityID, color: color, num: num)
        // ゲーム終了
        gameStatus = checkGameStatusUseCase.execute(context: .afterCubePlacement)
        guard gameStatus == .playing else { return }
        try? await Task.sleep(for: .seconds(1))
        guard isOutBreaking else { return }

        outbreakStateRepository.increaseCount()
        addGameLog(cityID: cityID)
        // ゲーム終了
        gameStatus = checkGameStatusUseCase.execute(context: .afterOutbreak)
        guard gameStatus == .playing else { return }

        outbreakHistoryCityIDs += [cityID]
        // 隣接都市全てに同様の処理を繰り返す
        let adjacentCityIDs: [String] = mapRepository.getAdjacentCities(cityID: cityID).map { $0.id }
        for adjacentCityID in adjacentCityIDs {
            await setVirusCubeInAdjacentCity(cityID: adjacentCityID, color: color)
        }
    }

    private func addGameLog(cityID: String) {
        guard let city = mapRepository.getCity(cityID: cityID) else { return }
        let gameLog = GameLog(message: "\(city.name)でアウトブレイクが発生した", group: .virus)
        gameLogRepository.addLog(log: gameLog)
    }
}
