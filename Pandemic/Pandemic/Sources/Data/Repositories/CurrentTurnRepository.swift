import Foundation

class CurrentTurnRepository {
    private let dataSource: UserDefaultsDataSource<CurrentTurn>

    init(dataSource: UserDefaultsDataSource<CurrentTurn>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "currentTurn")
    }

    func save(_ turn: CurrentTurn) {
        dataSource.save(turn)
    }

    func load() -> CurrentTurn? {
        dataSource.load()
    }

    func delete() {
        dataSource.delete()
    }
}
