final class DrawInfectionCardUseCase {
    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let infectionStateRepository: InfectionStateRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository

    private let setVirusCubeUseCase: SetVirusCubeUseCase

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        infectionStateRepository: InfectionStateRepository = .shared,
        infectionCardDeckRepository: InfectionCardDeckRepository = .shared,
        setVirusCubeUseCase: SetVirusCubeUseCase = SetVirusCubeUseCase()
    ) {
        self.mapRepository = mapRepository
        self.infectionStateRepository = infectionStateRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository

        self.setVirusCubeUseCase = setVirusCubeUseCase
    }

    // MARK: - Execute
    func execute() async {
        // 引く枚数を取得
        let infectionRatePosition = infectionStateRepository.load()?.infectionRatePosition ?? 0
        let iterNum = InfectionRateTable.rate(at: infectionRatePosition)
        for _ in 1...iterNum {
            guard let cityID = infectionCardDeckRepository.drawCard(),
                  let city = mapRepository.getCity(cityID: cityID)
            else { return }
            await setVirusCubeUseCase.execute(cityID: cityID, color: city.color, num: 1)
            try? await Task.sleep(for: .seconds(1))
        }
    }
}
