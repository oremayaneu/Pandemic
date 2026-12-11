import XCTest
@testable import Pandemic

final class InfectionCardDeckRepositoryTests: XCTestCase {
    private func makeRepository(drawPile: [String], discardPile: [String] = []) -> InfectionCardDeckRepository {
        let repository = InfectionCardDeckRepository(dataSource: makeTestDataSource())
        repository.updateCache(InfectionCardDeck(drawPile: drawPile, discardPile: discardPile))
        return repository
    }

    func testDrawCardTakesTopAndDiscards() {
        let repository = makeRepository(drawPile: ["a", "b", "c"])
        XCTAssertEqual(repository.drawCard(), "a")
        let deck = repository.load()
        XCTAssertEqual(deck?.drawPile, ["b", "c"])
        XCTAssertEqual(deck?.discardPile, ["a"])
    }

    func testDrawCardFromEmptyReturnsNil() {
        let repository = makeRepository(drawPile: [])
        XCTAssertNil(repository.drawCard())
    }

    func testDrawLastCardTakesBottomAndDiscards() {
        let repository = makeRepository(drawPile: ["a", "b", "c"])
        XCTAssertEqual(repository.drawLastCard(), "c")
        let deck = repository.load()
        XCTAssertEqual(deck?.drawPile, ["a", "b"])
        XCTAssertEqual(deck?.discardPile, ["c"])
    }

    func testDrawLastCardFromEmptyReturnsNil() {
        let repository = makeRepository(drawPile: [])
        XCTAssertNil(repository.drawLastCard())
    }

    func testPreviewTopSixCardsDoesNotConsume() {
        let repository = makeRepository(drawPile: ["a", "b", "c", "d", "e", "f", "g"])
        XCTAssertEqual(repository.previewTopSixCards(), ["a", "b", "c", "d", "e", "f"])
        XCTAssertEqual(repository.load()?.drawPile.count, 7)
    }

    func testPreviewTopSixCardsWithFewerCards() {
        let repository = makeRepository(drawPile: ["a", "b"])
        XCTAssertEqual(repository.previewTopSixCards(), ["a", "b"])
    }

    func testReplaceTopSixCardsReordersWithoutDuplication() {
        let repository = makeRepository(drawPile: ["a", "b", "c", "d", "e", "f", "g"])
        repository.replaceTopSixCards(cardIDs: ["f", "e", "d", "c", "b", "a"])
        XCTAssertEqual(repository.load()?.drawPile, ["f", "e", "d", "c", "b", "a", "g"])
    }

    func testReplaceTopSixCardsWhenPileSmallerThanCards() {
        let repository = makeRepository(drawPile: ["a", "b"])
        repository.replaceTopSixCards(cardIDs: ["b", "a"])
        XCTAssertEqual(repository.load()?.drawPile, ["b", "a"])
    }

    func testHandleIntensifyPutsDiscardOnTopAndClearsDiscard() {
        let repository = makeRepository(drawPile: ["x", "y"], discardPile: ["a", "b", "c"])
        repository.handleIntensify()
        let deck = repository.load()
        XCTAssertEqual(deck?.discardPile, [])
        XCTAssertEqual(deck?.drawPile.count, 5)
        XCTAssertEqual(Set(deck?.drawPile.prefix(3) ?? []), ["a", "b", "c"])
        XCTAssertEqual(Array(deck?.drawPile.suffix(2) ?? []), ["x", "y"])
    }

    func testRemoveFromDiscardPile() {
        let repository = makeRepository(drawPile: [], discardPile: ["a", "b"])
        repository.removeFromDiscardPile(cardID: "a")
        XCTAssertEqual(repository.load()?.discardPile, ["b"])
    }

    func testSaveLoadDeleteRoundTrip() {
        let dataSource: UserDefaultsDataSource<InfectionCardDeck> = makeTestDataSource()
        let repository = InfectionCardDeckRepository(dataSource: dataSource)
        repository.updateCache(InfectionCardDeck(drawPile: ["a"], discardPile: ["b"]))
        repository.save()

        let reloaded = InfectionCardDeckRepository(dataSource: dataSource)
        XCTAssertEqual(reloaded.load()?.drawPile, ["a"])
        XCTAssertEqual(reloaded.load()?.discardPile, ["b"])

        reloaded.delete()
        XCTAssertNil(InfectionCardDeckRepository(dataSource: dataSource).load())
    }
}
