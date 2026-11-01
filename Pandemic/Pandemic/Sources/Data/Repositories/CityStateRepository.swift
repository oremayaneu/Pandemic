import Combine
import Foundation

class CityStateRepository {
    // MARK: - Singleton

    static let shared = CityStateRepository()

    // MARK: - Property

    private var cachedStates: [String: CityState]?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<[String: CityState]?, Never>(nil)

    var statePublisher: AnyPublisher<[String: CityState]?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<[String: CityState]>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<[String: CityState]>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "cityStates")
    }

    // MARK: - Action

    func updateCache(_ states: [String: CityState]) {
        cachedStates = states
        stateSubject.send(states)
    }

    func save(_ states: [String: CityState]) {
        dataSource.save(states)
    }

    func load() -> [String: CityState]? {
        if let cached = cachedStates {
            return cached
        }
        let loaded = dataSource.load()
        cachedStates = loaded
        return loaded
    }

    func delete() {
        dataSource.delete()
        cachedStates = nil
        stateSubject.send(nil)
    }
}
