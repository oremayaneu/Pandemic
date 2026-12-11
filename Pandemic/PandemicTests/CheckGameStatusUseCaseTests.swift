import XCTest
@testable import Pandemic

final class CheckGameStatusUseCaseTests: XCTestCase {
    func testPlayingByDefault() {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.playerCardDeckRepository.updateCache(PlayerCardDeck(drawPile: ["a", "b"]))
        let useCase = support.checkGameStatusUseCase
        XCTAssertEqual(useCase.execute(context: .afterCureDiscovery, needsNotification: false), .playing)
        XCTAssertEqual(useCase.execute(context: .afterCubePlacement, needsNotification: false), .playing)
        XCTAssertEqual(useCase.execute(context: .afterOutbreak, needsNotification: false), .playing)
        XCTAssertEqual(useCase.execute(context: .beforePlayerCardDraw, needsNotification: false), .playing)
        XCTAssertEqual(useCase.execute(context: .onResume, needsNotification: false), .playing)
    }

    func testWonWhenAllCuresDiscovered() {
        let support = UseCaseTestSupport()
        support.curesStateRepository.updateCache(
            CuresState(blue: .discovered, yellow: .discovered, black: .discovered, red: .eradicated)
        )
        XCTAssertEqual(
            support.checkGameStatusUseCase.execute(context: .afterCureDiscovery, needsNotification: false),
            .won
        )
        XCTAssertEqual(
            support.checkGameStatusUseCase.execute(context: .onResume, needsNotification: false),
            .won
        )
    }

    func testLostWhenCubesExceedSupply() {
        let support = UseCaseTestSupport()
        // 青キューブを25個配置（供給24個を超過）
        var overrides: [String: [VirusColor: Int]] = [:]
        let blueCities = support.mapRepository.getAllCities().filter { $0.color == .blue }
        for city in blueCities.prefix(8) {
            overrides[city.id] = [.blue: 3, .yellow: 0, .black: 0, .red: 0]
        }
        overrides[blueCities[8].id] = [.blue: 1, .yellow: 0, .black: 0, .red: 0]
        support.setUpCityStates(overrides: overrides)
        XCTAssertEqual(
            support.checkGameStatusUseCase.execute(context: .afterCubePlacement, needsNotification: false),
            .lost
        )
    }

    func testLostWhenOutbreakCountReachesEight() {
        let support = UseCaseTestSupport()
        support.outbreakStateRepository.updateCache(OutbreakState(outbreakCount: 8))
        XCTAssertEqual(
            support.checkGameStatusUseCase.execute(context: .afterOutbreak, needsNotification: false),
            .lost
        )
        XCTAssertEqual(
            support.checkGameStatusUseCase.execute(context: .onResume, needsNotification: false),
            .lost
        )
    }

    func testLostWhenPlayerDeckHasFewerThanTwoCards() {
        let support = UseCaseTestSupport()
        support.playerCardDeckRepository.updateCache(PlayerCardDeck(drawPile: ["a"]))
        XCTAssertEqual(
            support.checkGameStatusUseCase.execute(context: .beforePlayerCardDraw, needsNotification: false),
            .lost
        )
        // 再開時は山札判定をスキップする
        support.setUpCityStates()
        XCTAssertEqual(
            support.checkGameStatusUseCase.execute(context: .onResume, needsNotification: false),
            .playing
        )
    }
}
