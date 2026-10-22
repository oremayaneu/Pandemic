import Foundation

class CuresStateRepository {
    private let dataSource: UserDefaultsDataSource<CuresState>

    init(dataSource: UserDefaultsDataSource<CuresState>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "curesState")
    }

    func save(_ state: CuresState) {
        dataSource.save(state)
    }

    func load() -> CuresState? {
        dataSource.load()
    }

    func delete() {
        dataSource.delete()
    }
}
