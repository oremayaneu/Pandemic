final class RemoveVirusCubeUseCase {
    // MARK: - Enum

    enum Phase {
        case treatDisease
        case move
    }

    // MARK: - Dependency

    private let playerRepository: PlayerRepository
    private let cityStateRepository: CityStateRepository
    private let curesStateRepository: CuresStateRepository

    // MARK: - Initialization

    init(
        playerRepository: PlayerRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared
    ) {
        self.playerRepository = playerRepository
        self.cityStateRepository = cityStateRepository
        self.curesStateRepository = curesStateRepository
    }

    // MARK: - Execute
    /// キューブの除去
    /// プレイヤーが衛生兵または治療薬が発見以上であれば全て除去
    func execute(playerID: String, cityID: String, color: VirusColor? = nil, phase: Phase) {
        guard let player = playerRepository.getPlayer(id: playerID),
              let curesState = curesStateRepository.load()
        else { return }

        var num: RemoveCubeNum = .none

        switch phase {
        case .treatDisease:
            guard let color else { return }
            let cureStatus = curesState.getStatus(color)
            if player.role == .medic || cureStatus != .notFound {
                num = .all
            } else {
                num = .one
            }

            cityStateRepository.removeVirusCube(
                in: cityID,
                color: color,
                num: num
            )
        case .move:
            if player.role == .medic {
                let colors: [VirusColor] = curesState.getCureFoundColors()
                num = .all

                for color in colors {
                    cityStateRepository.removeVirusCube(
                        in: cityID,
                        color: color,
                        num: num
                    )
                }
            }
        }

        // TODO: 根絶チェック
    }
}
