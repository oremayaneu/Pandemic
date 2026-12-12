import Combine

class CurrentTurnRepository {
    // MARK: - Singleton

    static let shared = CurrentTurnRepository()
    
    // MARK: - Property

    private var cachedTurn: CurrentTurn?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<CurrentTurn?, Never>(nil)

    var statePublisher: AnyPublisher<CurrentTurn?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<CurrentTurn>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<CurrentTurn>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "currentTurn")
    }

    // MARK: - Action

    func updateCache(_ turn: CurrentTurn) {
        cachedTurn = turn
        stateSubject.send(turn)
    }

    func save() {
        guard let cachedTurn else { return }
        dataSource.save(cachedTurn)
    }

    func load() -> CurrentTurn? {
        if let cached = cachedTurn {
            return cached
        }
        let loaded = dataSource.load()
        cachedTurn = loaded
        return loaded
    }

    func delete() {
        dataSource.delete()
        cachedTurn = nil
        stateSubject.send(nil)
    }

    func nextPhase(nextPlayerID: String? = nil) {
        guard let cachedTurn,
              let nextTurn = cachedTurn.nextPhase(nextPlayerID: nextPlayerID) else { return }
        updateCache(nextTurn)
    }

    func finishAction() {
        guard let cachedTurn else { return }
        let nextTurn = CurrentTurn(
            currentPlayerId: cachedTurn.currentPlayerId,
            phase: .cardDraw,
            actionCount: 0,
            isExecutedOperationsExpertMove: cachedTurn.isExecutedOperationsExpertMove,
            isActiveOneQuietNight: cachedTurn.isActiveOneQuietNight
        )
        updateCache(nextTurn)
    }

    func setOperationsExpertMoveExecuted() {
        guard var newTurn = cachedTurn else { return }
        newTurn.isExecutedOperationsExpertMove = true
        updateCache(newTurn)
    }

    func setOneQuietNightActive(_ isActive: Bool) {
        guard var newTurn = cachedTurn else { return }
        newTurn.isActiveOneQuietNight = isActive
        updateCache(newTurn)
    }
}
