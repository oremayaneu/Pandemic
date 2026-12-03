import Combine

class PlayerCardDeckRepository {
    // MARK: - Singleton

    static let shared = PlayerCardDeckRepository()
    
    // MARK: - Property

    private var cachedDeck: PlayerCardDeck?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<PlayerCardDeck?, Never>(nil)

    var statePublisher: AnyPublisher<PlayerCardDeck?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<PlayerCardDeck>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<PlayerCardDeck>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "playerCardDeck")
    }

    // MARK: - Action

    func updateCache(_ deck: PlayerCardDeck) {
        cachedDeck = deck
        stateSubject.send(deck)
    }

    func save() {
        guard let cachedDeck else { return }
        dataSource.save(cachedDeck)
    }

    func load() -> PlayerCardDeck? {
        if let cached = cachedDeck {
            return cached
        }
        let loaded = dataSource.load()
        cachedDeck = loaded
        return loaded
    }

    func delete() {
        dataSource.delete()
        cachedDeck = nil
        stateSubject.send(nil)
    }

    func drawCard() -> String? {
        guard let cachedDeck else { return nil }
        var drawPile = cachedDeck.drawPile

        // 山札が0枚の場合、敗北
        guard !drawPile.isEmpty else { return nil }
        let drawnCard = drawPile.removeFirst()
        updateCache(PlayerCardDeck(drawPile: drawPile, discardPile: cachedDeck.discardPile))
        return drawnCard
    }

    func discardCard(cardID: String) {
        guard let cachedDeck else { return }
        updateCache(
            PlayerCardDeck(drawPile: cachedDeck.drawPile,
                           discardPile: cachedDeck.discardPile + [cardID])
        )
    }

    /// 捨て札からカードを回収
    func retrieveCard(cardID: String) {
        guard let cachedDeck,
              cachedDeck.discardPile.contains(cardID)
        else { return }
        updateCache(
            PlayerCardDeck(drawPile: cachedDeck.drawPile,
                           discardPile: cachedDeck.discardPile.filter({ $0 != cardID }))
        )
    }
}
