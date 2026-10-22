import Foundation

class PlayerStateRepository {
    private let dataSource: UserDefaultsDataSource<[String: PlayerState]>

    init(dataSource: UserDefaultsDataSource<[String: PlayerState]>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "playerState")
    }

    func save(_ states: [String: PlayerState]) {
        dataSource.save(states)
    }

    func load() -> [String: PlayerState]? {
        dataSource.load()
    }

    func delete() {
        dataSource.delete()
    }
}
