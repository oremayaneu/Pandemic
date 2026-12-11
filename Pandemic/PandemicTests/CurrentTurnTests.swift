import XCTest
@testable import Pandemic

final class CurrentTurnTests: XCTestCase {

    func testActionPhaseCountsUpToFour() {
        var turn = CurrentTurn(currentPlayerId: "Player1", phase: .action, actionCount: 1)
        for expected in 2...4 {
            turn = turn.nextPhase(nextPlayerID: "Player2")!
            XCTAssertEqual(turn.phase, .action)
            XCTAssertEqual(turn.actionCount, expected)
            XCTAssertEqual(turn.currentPlayerId, "Player1")
        }
    }

    func testAfterFourthActionMovesToCardDraw() {
        let turn = CurrentTurn(currentPlayerId: "Player1", phase: .action, actionCount: 4)
        let next = turn.nextPhase(nextPlayerID: "Player2")!
        XCTAssertEqual(next.phase, .cardDraw)
        XCTAssertEqual(next.actionCount, 0)
    }

    func testCardDrawMovesToInfection() {
        let turn = CurrentTurn(currentPlayerId: "Player1", phase: .cardDraw, actionCount: 0)
        let next = turn.nextPhase(nextPlayerID: "Player2")!
        XCTAssertEqual(next.phase, .infection)
        XCTAssertEqual(next.currentPlayerId, "Player1")
    }

    func testInfectionPassesToNextPlayer() {
        let turn = CurrentTurn(currentPlayerId: "Player1", phase: .infection, actionCount: 0)
        let next = turn.nextPhase(nextPlayerID: "Player2")!
        XCTAssertEqual(next.phase, .action)
        XCTAssertEqual(next.actionCount, 1)
        XCTAssertEqual(next.currentPlayerId, "Player2")
    }

    func testInfectionWithoutNextPlayerReturnsNil() {
        let turn = CurrentTurn(currentPlayerId: "Player1", phase: .infection, actionCount: 0)
        XCTAssertNil(turn.nextPhase(nextPlayerID: nil))
    }
}
