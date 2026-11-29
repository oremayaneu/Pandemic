import Combine

class InfectionStateRepository {
    // MARK: - Singleton

    static let shared = InfectionStateRepository()

    // MARK: - Property

    private var cachedState: InfectionState?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<InfectionState?, Never>(nil)

    var statePublisher: AnyPublisher<InfectionState?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<InfectionState>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<InfectionState>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "infectionState")
    }

    // MARK: - Action

    func updateCache(_ state: InfectionState) {
        cachedState = state
        stateSubject.send(state)
    }

    func save() {
        guard let cachedState else { return }
        dataSource.save(cachedState)
    }

    func load() -> InfectionState? {
        if let cached = cachedState {
            return cached
        }
        let loaded = dataSource.load()
        cachedState = loaded
        return loaded
    }

    func delete() {
        dataSource.delete()
        cachedState = nil
        stateSubject.send(nil)
    }

    func increaseRate() {
        guard var cachedState else { return }
        cachedState.increaseRate()
        updateCache(cachedState)
    }
}
