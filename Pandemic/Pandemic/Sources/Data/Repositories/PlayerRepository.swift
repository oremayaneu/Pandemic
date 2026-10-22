import Foundation

class PlayerRepository {
    private let dataSource: UserDefaultsDataSource<[Player]>

    init(dataSource: UserDefaultsDataSource<[Player]>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "players")
    }

    func save(_ players: [Player]) {
        dataSource.save(players)
    }

    func load() -> [Player]? {
        dataSource.load()
    }

    func delete() {
        dataSource.delete()
    }
}
