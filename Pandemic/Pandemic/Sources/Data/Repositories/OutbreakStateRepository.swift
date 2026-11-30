import Combine

class OutbreakStateRepository {
    // MARK: - Singleton

    static let shared = OutbreakStateRepository()
    
    // MARK: - Property

    private var cachedState: OutbreakState?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<OutbreakState?, Never>(nil)

    var statePublisher: AnyPublisher<OutbreakState?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<OutbreakState>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<OutbreakState>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "outbreakState")
    }

    // MARK: - Action

    func updateCache(_ state: OutbreakState) {
        cachedState = state
        stateSubject.send(state)
    }

    func save() {
        guard let cachedState else { return }
        dataSource.save(cachedState)
    }

    func load() -> OutbreakState? {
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

    func increaseCount() {
        guard let cachedState else { return }
        var newState = cachedState
        newState.increaseCount()
        updateCache(newState)
    }

    var isFullCount: Bool {
        guard let cachedState else { return false }
        return cachedState.outbreakCount == 8
    }
}
