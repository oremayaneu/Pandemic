final class DrawInfectionCardUseCase {
    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let infectionStateRepository: InfectionStateRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository
    private let gameLogRepository: GameLogRepository

    private let setVirusCubeUseCase: SetVirusCubeUseCase

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        infectionStateRepository: InfectionStateRepository = .shared,
        infectionCardDeckRepository: InfectionCardDeckRepository = .shared,
        gameLogRepository: GameLogRepository = .shared,
        setVirusCubeUseCase: SetVirusCubeUseCase = SetVirusCubeUseCase()
    ) {
        self.mapRepository = mapRepository
        self.infectionStateRepository = infectionStateRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository
        self.gameLogRepository = gameLogRepository

        self.setVirusCubeUseCase = setVirusCubeUseCase
    }

    // MARK: - Execute
    func execute() async -> GameStatus {
        var gameStatus: GameStatus = .playing
        // 引く枚数を取得
        guard let infectionRatePosition = infectionStateRepository.load()?.infectionRatePosition else { return .playing }
        let iterNum = InfectionRateTable.rate(at: infectionRatePosition)
        guard iterNum > 0 else { return .playing }
        for _ in 1...iterNum {
            guard let cityID = infectionCardDeckRepository.drawCard(),
                  let city = mapRepository.getCity(cityID: cityID)
            else { break }

            let gameLog = GameLog(message: "感染カード (\(city.name)) を引いた", group: .virus)
            gameLogRepository.addLog(log: gameLog)

            gameStatus = await setVirusCubeUseCase.execute(cityID: cityID, color: city.color, num: 1)
            guard gameStatus == .playing else { break }
            try? await Task.sleep(for: .seconds(1))
        }
        return gameStatus
    }
}
