final class RemoveVirusCubeUseCase {
    // MARK: - Enum

    enum Phase {
        case treatDisease
        case move
        case discoverCure
    }

    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let cityStateRepository: CityStateRepository
    private let curesStateRepository: CuresStateRepository
    private let gameLogRepository: GameLogRepository

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        cityStateRepository: CityStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
        gameLogRepository: GameLogRepository = .shared
    ) {
        self.mapRepository = mapRepository
        self.cityStateRepository = cityStateRepository
        self.curesStateRepository = curesStateRepository
        self.gameLogRepository = gameLogRepository
    }

    // MARK: - Execute
    /// キューブの除去
    func execute(player: Player, cityID: String, color: VirusColor? = nil, phase: Phase) {
        guard let curesState = curesStateRepository.load(),
              let city = mapRepository.getCity(cityID: cityID)
        else { return }

        var num: RemoveCubeNum = .none

        switch phase {
        case .treatDisease:
            // プレイヤーが衛生兵または治療薬が発見以上であれば全て除去
            guard let color else { return }
            let cureStatus = curesState.getStatus(color)
            if player.role == .medic || cureStatus != .notDiscovered {
                num = .all
            } else {
                num = .one
            }

            cityStateRepository.removeVirusCube(
                in: cityID,
                color: color,
                num: num
            )

            let gameLog = GameLog(message: "\(city.name)のキューブ (\(color)) を\(num == .one ? "1つ" : "全て")取り除いた", group: .player)
            gameLogRepository.addLog(log: gameLog)
        case .move, .discoverCure:
            // プレイヤーが衛生兵かつ治療薬が発見以上であれば全て除去
            if player.role == .medic {
                let colors: [VirusColor] = curesState.getCureDiscoveredColors()
                num = .all

                for color in colors {
                    cityStateRepository.removeVirusCube(
                        in: cityID,
                        color: color,
                        num: num
                    )

                    let gameLog = GameLog(message: "\(city.name)のキューブ (\(color)) を全て取り除いた", group: .player)
                    gameLogRepository.addLog(log: gameLog)
                }
            }
        }

        // 根絶チェック
        guard let cityStates = cityStateRepository.load() else { return }
        var usedCubes: [VirusColor: Int] = [:]
        for color in VirusColor.allCases {
            usedCubes[color] = 0
        }
        for cityState in cityStates.values {
            for (color, count) in cityState.cubes {
                usedCubes[color, default: 0] += count
            }
        }
        for color in VirusColor.allCases {
            let cureStatus = curesState.getStatus(color)
            if usedCubes[color] == 0 && cureStatus == .discovered {
                curesStateRepository.eradicateCure(of: color)

                let gameLog = GameLog(message: "ウイルス (\(color)) を根絶した", group: .player)
                gameLogRepository.addLog(log: gameLog)
            }
        }
    }
}
