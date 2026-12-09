final class ShareKnowledgeUseCase {

    // MARK: - Enum

    enum MethodShareKnowledge: String {
        case give = "渡す"
        case take = "受け取る"
    }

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
    /// プレイヤーカードをやり取りする
    /// - parameters
    ///     - currentPlayerID: 行動中のプレイヤー
    ///     - targetPlayerID: 交換先のプレイヤー
    ///     - cityID: 交換する都市
    ///     - method: 渡すか受け取るか
    func execute(currentPlayerID: String, targetPlayerID: String, cityID: String, method: MethodShareKnowledge) {
        let gameLog: GameLog
        guard let city = mapRepository.getCity(cityID: cityID) else { return }

        switch method {
        case .give:
            playerStateRepository.giveCard(from: currentPlayerID, to: targetPlayerID, cardID: cityID)
            gameLog = GameLog(message: "\(currentPlayerID)が\(targetPlayerID)に都市カード (\(city.name)) を渡した", group: .player)
        case .take:
            playerStateRepository.giveCard(from: targetPlayerID, to: currentPlayerID, cardID: cityID)
            gameLog = GameLog(message: "\(currentPlayerID)が\(targetPlayerID)から都市カード (\(city.name)) を受け取った", group: .player)
        }

        gameLogRepository.addLog(log: gameLog)
    }
}
