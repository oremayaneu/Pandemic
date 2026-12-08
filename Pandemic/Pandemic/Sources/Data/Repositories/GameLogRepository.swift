import Combine

class GameLogRepository {
    // MARK: - Singleton

    static let shared = GameLogRepository()

    // MARK: - Property

    private var cachedLogs: [GameLog]?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<[GameLog]?, Never>(nil)

    var statePublisher: AnyPublisher<[GameLog]?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<[GameLog]>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<[GameLog]>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "gameLog")
    }

    // MARK: - Action

    func updateCache(_ logs: [GameLog]) {
        cachedLogs = logs
        stateSubject.send(logs)
    }

    func save() {
        dataSource.save(cachedLogs ?? [])
    }

    func load() -> [GameLog] {
        if let cached = cachedLogs {
            return cached
        }
        let loaded = dataSource.load()
        cachedLogs = loaded
        return loaded ?? []
    }

    func delete() {
        dataSource.delete()
        cachedLogs = nil
        stateSubject.send(nil)
    }

    func addLog(log: GameLog) {
        var logs = cachedLogs ?? []
        logs.append(log)
        updateCache(logs)
    }
}
