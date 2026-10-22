import Combine
import Foundation

class CurrentTurnRepository {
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

    func save(_ turn: CurrentTurn) {
        dataSource.save(turn)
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
}
