import Combine
import Foundation

class PlayerRepository {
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

    func save(_ players: [Player]) {
        dataSource.save(players)
    }

    func load() -> [Player]? {
        if let cached = cachedPlayers {
            return cached
        }
        let loaded = dataSource.load()
        cachedPlayers = loaded
        return loaded
    }

    func delete() {
        dataSource.delete()
        cachedPlayers = nil
        stateSubject.send(nil)
    }
}
