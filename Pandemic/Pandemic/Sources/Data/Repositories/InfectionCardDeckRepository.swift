import Combine

class InfectionCardDeckRepository {
    // MARK: - Singleton

    static let shared = InfectionCardDeckRepository()

    // MARK: - Property

    private var cachedDeck: InfectionCardDeck?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<InfectionCardDeck?, Never>(nil)

    var statePublisher: AnyPublisher<InfectionCardDeck?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<InfectionCardDeck>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<InfectionCardDeck>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "infectionCardDeck")
    }

    // MARK: - Action

    func updateCache(_ deck: InfectionCardDeck) {
        cachedDeck = deck
        stateSubject.send(deck)
    }

    func save() {
        guard let cachedDeck else { return }
        dataSource.save(cachedDeck)
    }

    func load() -> InfectionCardDeck? {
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
        guard !drawPile.isEmpty else { return nil }
        let drawnCard = drawPile.removeFirst()
        updateCache(InfectionCardDeck(drawPile: drawPile, discardPile: cachedDeck.discardPile + [drawnCard]))
        return drawnCard
    }

    // イベントカード: 予測
    func previewTopSixCards() -> [String] {
        guard let cachedDeck else { return [] }
        var drawPile = cachedDeck.drawPile
        var topCardIDs: [String] = []
        for _ in 1...6 {
            guard drawPile.count > 0 else { break }
            topCardIDs.append(drawPile.removeFirst())
        }
        return topCardIDs
    }

    func replaceTopSixCards(cardIDs: [String]) {
        guard let cachedDeck else { return }
        // 並べ替え済みのcardIDsと、元の山札の上から(cardIDs)番目までを置換する
        var newDrawPile: [String]
        if cachedDeck.drawPile.count <= cardIDs.count {
            newDrawPile = cardIDs
        } else {
            newDrawPile = cardIDs + cachedDeck.drawPile[cardIDs.count...]
        }
        updateCache(InfectionCardDeck(drawPile: newDrawPile, discardPile: cachedDeck.discardPile))
    }

    // エピデミックPh.2: 感染
    func drawLastCard() -> String? {
        guard let cachedDeck else { return nil }
        var drawPile = cachedDeck.drawPile
        guard !drawPile.isEmpty else { return nil }
        let drawnCard = drawPile.removeLast()
        updateCache(InfectionCardDeck(drawPile: drawPile, discardPile: cachedDeck.discardPile + [drawnCard]))
        return drawnCard
    }

    // エピデミックPh.3: 度合いの増加
    func handleIntensify() {
        guard let cachedDeck else { return }
        let shuffledDiscardPile = cachedDeck.discardPile.shuffled()
        updateCache(InfectionCardDeck(drawPile: shuffledDiscardPile + cachedDeck.drawPile, discardPile: []))
    }

    // 捨て札から除外
    func removeFromDiscardPile(cardID: String) {
        guard let cachedDeck,
              cachedDeck.discardPile.contains(cardID)
        else { return }
        let newDiscardPile = cachedDeck.discardPile.filter({ $0 != cardID })
        updateCache(InfectionCardDeck(drawPile: cachedDeck.drawPile, discardPile: newDiscardPile))
    }
}
