import XCTest
@testable import Pandemic

final class PlayerStateRepositoryTests: XCTestCase {
    private func makeRepository() -> PlayerStateRepository {
        let repository = PlayerStateRepository(dataSource: makeTestDataSource())
        repository.updateCache([
            "Player1": PlayerState(playerId: "Player1", hand: ["atlanta"], currentCityId: "atlanta"),
            "Player2": PlayerState(playerId: "Player2", hand: [], currentCityId: "atlanta")
        ])
        return repository
    }

    func testMovePlayer() {
        let repository = makeRepository()
        repository.movePlayer(playerID: "Player1", toCityID: "chicago")
        XCTAssertEqual(repository.getPlayerState(from: "Player1")?.currentCityId, "chicago")
    }

    func testGetAndDiscardCard() {
        let repository = makeRepository()
        repository.getCard(playerID: "Player2", cardID: "chicago")
        XCTAssertEqual(repository.getPlayerState(from: "Player2")?.hand, ["chicago"])
        repository.discardCard(playerID: "Player2", cardID: "chicago")
        XCTAssertEqual(repository.getPlayerState(from: "Player2")?.hand, [])
    }

    func testGiveCard() {
        let repository = makeRepository()
        repository.giveCard(from: "Player1", to: "Player2", cardID: "atlanta")
        XCTAssertEqual(repository.getPlayerState(from: "Player1")?.hand, [])
        XCTAssertEqual(repository.getPlayerState(from: "Player2")?.hand, ["atlanta"])
    }

    func testGiveCardNotInHandDoesNothing() {
        let repository = makeRepository()
        repository.giveCard(from: "Player1", to: "Player2", cardID: "chicago")
        XCTAssertEqual(repository.getPlayerState(from: "Player1")?.hand, ["atlanta"])
        XCTAssertEqual(repository.getPlayerState(from: "Player2")?.hand, [])
    }

    func testGetExtraCardStoresOnlyOne() {
        let repository = makeRepository()
        XCTAssertTrue(repository.getExtraCardFromDiscardPile(playerID: "Player1", cardID: "airlift"))
        XCTAssertFalse(repository.getExtraCardFromDiscardPile(playerID: "Player1", cardID: "forecast"))
        XCTAssertEqual(repository.getPlayerState(from: "Player1")?.extraCardID, "airlift")
    }

    func testRemoveExtraCard() {
        let repository = makeRepository()
        repository.getExtraCardFromDiscardPile(playerID: "Player1", cardID: "airlift")
        repository.removeExtraCardFromDiscardPile(playerID: "Player1", cardID: "airlift")
        XCTAssertNil(repository.getPlayerState(from: "Player1")?.extraCardID)
    }
}
