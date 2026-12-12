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

    // MARK: - フラグ引き継ぎ

    func testFlagsAreCarriedWithinTurn() {
        let turn = CurrentTurn(
            currentPlayerId: "Player1", phase: .action, actionCount: 4,
            isExecutedOperationsExpertMove: true, isActiveOneQuietNight: true
        )
        let cardDraw = turn.nextPhase(nextPlayerID: "Player2")!
        XCTAssertTrue(cardDraw.isExecutedOperationsExpertMove)
        XCTAssertTrue(cardDraw.isActiveOneQuietNight)
        let infection = cardDraw.nextPhase(nextPlayerID: "Player2")!
        XCTAssertTrue(infection.isExecutedOperationsExpertMove)
        XCTAssertTrue(infection.isActiveOneQuietNight)
    }

    func testFlagsAreResetOnTurnChange() {
        let turn = CurrentTurn(
            currentPlayerId: "Player1", phase: .infection, actionCount: 0,
            isExecutedOperationsExpertMove: true, isActiveOneQuietNight: true
        )
        let next = turn.nextPhase(nextPlayerID: "Player2")!
        XCTAssertFalse(next.isExecutedOperationsExpertMove)
        XCTAssertFalse(next.isActiveOneQuietNight)
    }

    func testRepositoryFlagUpdatesSurviveSaveAndLoad() {
        let dataSource: UserDefaultsDataSource<CurrentTurn> = makeTestDataSource()
        let repository = CurrentTurnRepository(dataSource: dataSource)
        repository.updateCache(CurrentTurn(currentPlayerId: "Player1", phase: .action, actionCount: 1))
        repository.setOperationsExpertMoveExecuted()
        repository.setOneQuietNightActive(true)
        repository.save()

        let reloaded = CurrentTurnRepository(dataSource: dataSource).load()
        XCTAssertEqual(reloaded?.isExecutedOperationsExpertMove, true)
        XCTAssertEqual(reloaded?.isActiveOneQuietNight, true)
    }

    func testFinishActionCarriesFlags() {
        let repository = CurrentTurnRepository(dataSource: makeTestDataSource())
        repository.updateCache(CurrentTurn(
            currentPlayerId: "Player1", phase: .action, actionCount: 2,
            isExecutedOperationsExpertMove: true, isActiveOneQuietNight: true
        ))
        repository.finishAction()
        XCTAssertEqual(repository.load()?.phase, .cardDraw)
        XCTAssertEqual(repository.load()?.isExecutedOperationsExpertMove, true)
        XCTAssertEqual(repository.load()?.isActiveOneQuietNight, true)
    }
}
