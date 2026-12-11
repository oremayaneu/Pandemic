import XCTest
@testable import Pandemic

final class ActionUseCaseTests: XCTestCase {
    func testDiscoverCureWithCubesRemainingIsDiscovered() {
        let support = UseCaseTestSupport()
        support.setUpCityStates(overrides: [
            "atlanta": [.blue: 1, .yellow: 0, .black: 0, .red: 0]
        ])
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "atlanta", hand: [])])
        support.discoverCureUseCase.execute(color: .blue)
        XCTAssertEqual(support.curesStateRepository.load()?.getStatus(.blue), .discovered)
    }

    func testDiscoverCureWithNoCubesIsEradicated() {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "atlanta", hand: [])])
        support.discoverCureUseCase.execute(color: .blue)
        XCTAssertEqual(support.curesStateRepository.load()?.getStatus(.blue), .eradicated)
    }

    func testTreatDiseaseRemovesOneCube() {
        let support = UseCaseTestSupport()
        support.setUpCityStates(overrides: [
            "atlanta": [.blue: 3, .yellow: 0, .black: 0, .red: 0]
        ])
        support.removeVirusCubeUseCase.execute(
            player: Player(id: "Player1", role: .scientist),
            cityID: "atlanta", color: .blue, phase: .treatDisease
        )
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 2)
    }

    func testTreatDiseaseByMedicRemovesAllCubes() {
        let support = UseCaseTestSupport()
        support.setUpCityStates(overrides: [
            "atlanta": [.blue: 3, .yellow: 0, .black: 0, .red: 0]
        ])
        support.removeVirusCubeUseCase.execute(
            player: Player(id: "Player1", role: .medic),
            cityID: "atlanta", color: .blue, phase: .treatDisease
        )
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 0)
    }

    func testTreatDiseaseWithCureDiscoveredRemovesAllAndEradicates() {
        let support = UseCaseTestSupport()
        support.setUpCityStates(overrides: [
            "atlanta": [.blue: 2, .yellow: 0, .black: 0, .red: 0]
        ])
        support.curesStateRepository.updateCache(CuresState(blue: .discovered))
        support.removeVirusCubeUseCase.execute(
            player: Player(id: "Player1", role: .scientist),
            cityID: "atlanta", color: .blue, phase: .treatDisease
        )
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 0)
        XCTAssertEqual(support.curesStateRepository.load()?.getStatus(.blue), .eradicated)
    }

    func testShareKnowledgeGiveAndTake() {
        let support = UseCaseTestSupport()
        support.setUpPlayers([
            (id: "Player1", role: .scientist, cityID: "atlanta", hand: ["atlanta"]),
            (id: "Player2", role: .medic, cityID: "atlanta", hand: ["chicago"])
        ])
        let useCase = ShareKnowledgeUseCase(
            mapRepository: support.mapRepository,
            playerStateRepository: support.playerStateRepository,
            gameLogRepository: support.gameLogRepository
        )
        useCase.execute(currentPlayerID: "Player1", targetPlayerID: "Player2",
                        cityID: "atlanta", method: .give)
        XCTAssertEqual(support.playerStateRepository.getPlayerState(from: "Player2")?.hand,
                       ["chicago", "atlanta"])
        useCase.execute(currentPlayerID: "Player1", targetPlayerID: "Player2",
                        cityID: "chicago", method: .take)
        XCTAssertEqual(support.playerStateRepository.getPlayerState(from: "Player1")?.hand, ["chicago"])
    }

    func testBuildResearchStationAndMoveAndDiscard() {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "atlanta", hand: ["atlanta"])])
        support.playerCardDeckRepository.updateCache(PlayerCardDeck(drawPile: []))

        BuildResearchStationUseCase(
            mapRepository: support.mapRepository,
            cityStateRepository: support.cityStateRepository,
            gameLogRepository: support.gameLogRepository
        ).execute(buildCityID: "atlanta")
        XCTAssertEqual(support.cityStateRepository.getResearchStationCityIDs(), ["atlanta"])

        MovePlayerUseCase(
            mapRepository: support.mapRepository,
            playerStateRepository: support.playerStateRepository,
            gameLogRepository: support.gameLogRepository
        ).execute(playerID: "Player1", cityID: "chicago")
        XCTAssertEqual(support.playerStateRepository.getPlayerState(from: "Player1")?.currentCityId, "chicago")

        DiscardPlayerCardUseCase(
            playerCardDeckRepository: support.playerCardDeckRepository,
            playerStateRepository: support.playerStateRepository
        ).execute(playerID: "Player1", cardID: "atlanta")
        XCTAssertEqual(support.playerStateRepository.getPlayerState(from: "Player1")?.hand, [])
        XCTAssertEqual(support.playerCardDeckRepository.load()?.discardPile, ["atlanta"])
    }
}
