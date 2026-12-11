import XCTest
@testable import Pandemic

final class PlayerCardDeckRepositoryTests: XCTestCase {
    private func makeRepository(drawPile: [String], discardPile: [String] = []) -> PlayerCardDeckRepository {
        let repository = PlayerCardDeckRepository(dataSource: makeTestDataSource())
        repository.updateCache(PlayerCardDeck(drawPile: drawPile, discardPile: discardPile))
        return repository
    }

    func testDrawCardTakesTopWithoutDiscarding() {
        let repository = makeRepository(drawPile: ["a", "b"])
        XCTAssertEqual(repository.drawCard(), "a")
        let deck = repository.load()
        XCTAssertEqual(deck?.drawPile, ["b"])
        XCTAssertEqual(deck?.discardPile, [])
    }

    func testDrawCardFromEmptyReturnsNil() {
        let repository = makeRepository(drawPile: [])
        XCTAssertNil(repository.drawCard())
    }

    func testDiscardAndRetrieveCard() {
        let repository = makeRepository(drawPile: [], discardPile: ["a"])
        repository.discardCard(cardID: "b")
        XCTAssertEqual(repository.load()?.discardPile, ["a", "b"])
        repository.retrieveCard(cardID: "a")
        XCTAssertEqual(repository.load()?.discardPile, ["b"])
    }

    func testRetrieveMissingCardDoesNothing() {
        let repository = makeRepository(drawPile: [], discardPile: ["a"])
        repository.retrieveCard(cardID: "x")
        XCTAssertEqual(repository.load()?.discardPile, ["a"])
    }
}
