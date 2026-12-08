final class MovePlayerUseCase {
    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let playerStateRepository: PlayerStateRepository
    private let gameLogRepository: GameLogRepository

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        playerStateRepository: PlayerStateRepository = .shared,
        gameLogRepository: GameLogRepository = .shared
    ) {
        self.mapRepository = mapRepository
        self.playerStateRepository = playerStateRepository
        self.gameLogRepository = gameLogRepository
    }

    // MARK: - Execute
    /// プレイヤーを指定の都市に移動させる
    func execute(playerID: String, cityID: String) {
        guard let city = mapRepository.getCity(cityID: cityID) else { return }
        playerStateRepository.movePlayer(playerID: playerID, toCityID: city.id)

        let gameLog = GameLog(message: "\(playerID)が\(city.name)に移動した", group: .player)
        gameLogRepository.addLog(log: gameLog)
    }
}
