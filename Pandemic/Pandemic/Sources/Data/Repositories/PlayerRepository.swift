import Combine

class PlayerRepository {
    // MARK: - Singleton

    static let shared = PlayerRepository()
    
    // MARK: - Property

    private var cachedPlayers: [Player]?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<[Player]?, Never>(nil)

    var statePublisher: AnyPublisher<[Player]?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<[Player]>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<[Player]>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "players")
    }

    // MARK: - Action

    func updateCache(_ players: [Player]) {
        cachedPlayers = players
        stateSubject.send(players)
    }

    func save() {
        guard let cachedPlayers else { return }
        dataSource.save(cachedPlayers)
    }

    func load() -> [Player]? {
        if let cached = cachedPlayers {
            return sortedPlayer(cached)
        }
        let loaded = dataSource.load()
        cachedPlayers = loaded
        return sortedPlayer(loaded)
    }

    func delete() {
        dataSource.delete()
        cachedPlayers = nil
        stateSubject.send(nil)
    }

    func getPlayer(id: String) -> Player? {
        guard let cachedPlayers else { return nil }
        return cachedPlayers.filter { $0.id == id }.first
    }

    // MARK: - Private

    private func sortedPlayer(_ players: [Player]?) -> [Player] {
        guard let players else { return [] }
        return players.sorted(by: {$0.id < $1.id})
    }
}
