import Foundation

class CityStateRepository {
    private let dataSource: UserDefaultsDataSource<[String: CityState]>

    init(dataSource: UserDefaultsDataSource<[String: CityState]>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "cityStates")
    }

    func save(_ states: [String: CityState]) {
        dataSource.save(states)
    }

    func load() -> [String: CityState]? {
        dataSource.load()
    }

    func delete() {
        dataSource.delete()
    }
}
