import Foundation

class OutbreakStateRepository {
    private let dataSource: UserDefaultsDataSource<OutbreakState>

    init(dataSource: UserDefaultsDataSource<OutbreakState>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "outbreakState")
    }

    func save(_ state: OutbreakState) {
        dataSource.save(state)
    }

    func load() -> OutbreakState? {
        dataSource.load()
    }

    func delete() {
        dataSource.delete()
    }
}
