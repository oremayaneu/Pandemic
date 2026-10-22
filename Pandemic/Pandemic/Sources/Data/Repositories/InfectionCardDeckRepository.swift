import Foundation

class InfectionCardDeckRepository {
    private let dataSource: UserDefaultsDataSource<InfectionCardDeck>

    init(dataSource: UserDefaultsDataSource<InfectionCardDeck>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "infectionCardDeck")
    }

    func save(_ deck: InfectionCardDeck) {
        dataSource.save(deck)
    }

    func load() -> InfectionCardDeck? {
        dataSource.load()
    }

    func delete() {
        dataSource.delete()
    }
}
