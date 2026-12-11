import Combine

class PlayerStateRepository {
    // MARK: - Singleton

    static let shared = PlayerStateRepository()

    // MARK: - Property

    private var cachedPlayerStates: [String: PlayerState]?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<[String: PlayerState]?, Never>(nil)

    var statePublisher: AnyPublisher<[String: PlayerState]?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<[String: PlayerState]>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<[String: PlayerState]>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "playerState")
    }

    // MARK: - Action

    func updateCache(_ states: [String: PlayerState]) {
        cachedPlayerStates = states
        stateSubject.send(states)
    }

    func save() {
        guard let cachedPlayerStates else { return }
        dataSource.save(cachedPlayerStates)
    }

    func load() -> [String: PlayerState]? {
        if let cached = cachedPlayerStates {
            return cached
        }
        let loaded = dataSource.load()
        cachedPlayerStates = loaded
        return loaded
    }

    func delete() {
        dataSource.delete()
        cachedPlayerStates = nil
        stateSubject.send(nil)
    }

    func getPlayerState(from id: String) -> PlayerState? {
        guard let cachedPlayerStates else { return nil }
        return cachedPlayerStates[id]
    }

    func movePlayer(playerID: String, toCityID: String) {
        guard let cachedPlayerStates else { return }
        var newStates = cachedPlayerStates
        newStates[playerID]?.currentCityId = toCityID
        updateCache(newStates)
    }

    func getCard(playerID: String, cardID: String) {
        guard let cachedPlayerStates,
              let playerState = cachedPlayerStates[playerID]
        else { return }
        var newStates = cachedPlayerStates
        newStates[playerID] = playerState.getCard(cardID: cardID)
        updateCache(newStates)
    }

    func discardCard(playerID: String, cardID: String) {
        guard let cachedPlayerStates,
              let playerState = cachedPlayerStates[playerID]
        else { return }
        var newStates = cachedPlayerStates
        newStates[playerID] = playerState.discardCard(cardID: cardID)
        updateCache(newStates)
    }

    func giveCard(from fromPlayerID: String, to toPlayerID: String, cardID: String) {
        guard let cachedPlayerStates,
              let fromPlayerState = cachedPlayerStates[fromPlayerID],
              let toPlayerState = cachedPlayerStates[toPlayerID],
              fromPlayerState.hand.contains(cardID)
        else { return }
        var newStates = cachedPlayerStates
        newStates[fromPlayerID] = fromPlayerState.discardCard(cardID: cardID)
        newStates[toPlayerID] = toPlayerState.getCard(cardID: cardID)
        updateCache(newStates)
    }

    /// 手札に加えない特殊カードを取得。既に保管中の場合は取得せず false を返す
    @discardableResult
    func getExtraCardFromDiscardPile(playerID: String, cardID: String) -> Bool {
        guard let cachedPlayerStates,
              let playerState = cachedPlayerStates[playerID],
              playerState.extraCardID == nil
        else { return false }
        var newStates = cachedPlayerStates
        newStates[playerID] = playerState.getExtraCard(cardID: cardID)
        updateCache(newStates)
        return true
    }

    /// 手札に加えない特殊カードを除去
    func removeExtraCardFromDiscardPile(playerID: String, cardID: String) {
        guard let cachedPlayerStates,
              let playerState = cachedPlayerStates[playerID]
        else { return }
        var newStates = cachedPlayerStates
        newStates[playerID] = playerState.discardExtraCard(cardID: cardID)
        updateCache(newStates)
    }
}
