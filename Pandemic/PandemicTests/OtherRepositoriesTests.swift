import XCTest
@testable import Pandemic

final class OtherRepositoriesTests: XCTestCase {
    func testCuresStateRepositoryDiscoverAndEradicate() {
        let repository = CuresStateRepository(dataSource: makeTestDataSource())
        repository.updateCache(CuresState())
        XCTAssertFalse(repository.isAllDiscovered)
        for color in VirusColor.allCases {
            repository.discoverCure(of: color)
        }
        XCTAssertTrue(repository.isAllDiscovered)
        repository.eradicateCure(of: .blue)
        XCTAssertEqual(repository.load()?.status(of: .blue), .eradicated)
    }

    func testCurrentTurnRepositoryNextPhaseAndFinishAction() {
        let repository = CurrentTurnRepository(dataSource: makeTestDataSource())
        repository.updateCache(CurrentTurn(currentPlayerId: "Player1", phase: .action, actionCount: 4))
        repository.nextPhase()
        XCTAssertEqual(repository.load()?.phase, .cardDraw)
        repository.finishAction()
        XCTAssertEqual(repository.load()?.phase, .cardDraw)
        XCTAssertEqual(repository.load()?.actionCount, 0)
    }

    func testInfectionStateRepositoryIncreaseRateCapsAtMax() {
        let repository = InfectionStateRepository(dataSource: makeTestDataSource())
        repository.updateCache(InfectionState(infectionRatePosition: InfectionRateTable.maxPosition))
        repository.increaseRate()
        XCTAssertEqual(repository.load()?.infectionRatePosition, InfectionRateTable.maxPosition)
    }

    func testOutbreakStateRepositoryIncreaseCount() {
        let repository = OutbreakStateRepository(dataSource: makeTestDataSource())
        repository.updateCache(OutbreakState(outbreakCount: 7))
        repository.increaseCount()
        XCTAssertEqual(repository.load()?.outbreakCount, 8)
    }

    func testPlayerRepositoryGetPlayer() {
        let repository = PlayerRepository(dataSource: makeTestDataSource())
        repository.updateCache([
            Player(id: "Player1", role: .medic),
            Player(id: "Player2", role: .scientist)
        ])
        XCTAssertEqual(repository.getPlayer(id: "Player2")?.role, .scientist)
        XCTAssertNil(repository.getPlayer(id: "Player3"))
    }

    func testGameLogRepositoryAddLog() {
        let repository = GameLogRepository(dataSource: makeTestDataSource())
        repository.updateCache([])
        repository.addLog(log: GameLog(message: "テスト", group: .player))
        XCTAssertEqual(repository.load().count, 1)
        XCTAssertEqual(repository.load().first?.message, "テスト")
    }

    func testSaveLoadDeleteRoundTrip() {
        let dataSource: UserDefaultsDataSource<OutbreakState> = makeTestDataSource()
        let repository = OutbreakStateRepository(dataSource: dataSource)
        repository.updateCache(OutbreakState(outbreakCount: 3))
        repository.save()
        XCTAssertEqual(OutbreakStateRepository(dataSource: dataSource).load()?.outbreakCount, 3)
        repository.delete()
        XCTAssertNil(OutbreakStateRepository(dataSource: dataSource).load())
    }
}
