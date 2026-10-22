import Foundation

class PlayerCardDeckRepository {
    private let dataSource: UserDefaultsDataSource<PlayerCardDeck>

    init(dataSource: UserDefaultsDataSource<PlayerCardDeck>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "playerCardDeck")
    }

    func save(_ deck: PlayerCardDeck) {
        dataSource.save(deck)
    }

    func load() -> PlayerCardDeck? {
        dataSource.load()
    }

    func delete() {
        dataSource.delete()
    }
}
