import Combine

class CuresStateRepository {
    // MARK: - Singleton

    static let shared = CuresStateRepository()
    
    // MARK: - Property

    private var cachedState: CuresState?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<CuresState?, Never>(nil)

    var statePublisher: AnyPublisher<CuresState?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<CuresState>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<CuresState>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "curesState")
    }

    // MARK: - Action

    func updateCache(_ state: CuresState) {
        cachedState = state
        stateSubject.send(state)
    }

    func save() {
        guard let cachedState else { return }
        dataSource.save(cachedState)
    }

    func load() -> CuresState? {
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

    func discoverCure(of color: VirusColor) {
        guard var newState = cachedState else { return }
        newState.discoverCure(of: color)
        updateCache(newState)
    }

    func eradicateCure(of color: VirusColor) {
        guard var newState = cachedState else { return }
        newState.eradicateCure(of: color)
        updateCache(newState)
    }

    var isAllDiscovered: Bool {
        guard let cachedState else { return false }
        return cachedState.isAllDiscovered
    }
}
