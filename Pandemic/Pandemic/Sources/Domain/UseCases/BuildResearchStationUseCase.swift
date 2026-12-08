final class BuildResearchStationUseCase {
    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let cityStateRepository: CityStateRepository
    private let gameLogRepository: GameLogRepository

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        cityStateRepository: CityStateRepository = .shared,
        gameLogRepository: GameLogRepository = .shared
    ) {
        self.mapRepository = mapRepository
        self.cityStateRepository = cityStateRepository
        self.gameLogRepository = gameLogRepository
    }

    // MARK: - Execute
    /// 調査基地を建設する
    /// - parameters
    ///     - buildCityID: 建設する都市
    ///     - removeCityID: 基地の個数が上限の際に取り除く都市
    func execute(buildCityID: String, removeCityID: String? = nil) {
        guard let city = mapRepository.getCity(cityID: buildCityID) else { return }
        cityStateRepository.buildResearchStation(buildCityID: buildCityID, removeCityID: removeCityID)

        let gameLog: GameLog
        if let removeCityID,
           let removeCity = mapRepository.getCity(cityID: removeCityID) {
            gameLog = GameLog(message: "\(removeCity.name)から\(city.name)に調査基地を移設した", group: .player)
        } else {
            gameLog = GameLog(message: "\(city.name)に調査基地を建設した", group: .player)
        }
        gameLogRepository.addLog(log: gameLog)
    }
}
