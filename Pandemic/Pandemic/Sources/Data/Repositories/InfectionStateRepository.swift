import Foundation

class InfectionStateRepository {
    private let dataSource: UserDefaultsDataSource<InfectionState>

    init(dataSource: UserDefaultsDataSource<InfectionState>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "infectionState")
    }

    func save(_ state: InfectionState) {
        dataSource.save(state)
    }

    func load() -> InfectionState? {
        dataSource.load()
    }

    func delete() {
        dataSource.delete()
    }
}
