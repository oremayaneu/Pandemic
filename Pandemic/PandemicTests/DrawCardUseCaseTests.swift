import XCTest
@testable import Pandemic

final class DrawCardUseCaseTests: XCTestCase {
    func testDrawPlayerCardsAddsToHand() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "atlanta", hand: [])])
        support.playerCardDeckRepository.updateCache(
            PlayerCardDeck(drawPile: ["atlanta", "chicago", "miami"])
        )
        let status = await support.drawPlayerCardUseCase.execute(playerID: "Player1")
        XCTAssertEqual(status, .playing)
        XCTAssertEqual(support.playerStateRepository.getPlayerState(from: "Player1")?.hand,
                       ["atlanta", "chicago"])
    }

    func testDrawPlayerCardsWithInsufficientDeckLoses() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "atlanta", hand: [])])
        support.playerCardDeckRepository.updateCache(PlayerCardDeck(drawPile: ["atlanta"]))
        let status = await support.drawPlayerCardUseCase.execute(playerID: "Player1")
        XCTAssertEqual(status, .lost)
        XCTAssertEqual(support.playerStateRepository.getPlayerState(from: "Player1")?.hand, [])
    }

    func testEpidemicIncreasesRateInfectsBottomAndIntensifies() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "tokyo", hand: [])])
        support.playerCardDeckRepository.updateCache(
            PlayerCardDeck(drawPile: ["epidemic", "atlanta"])
        )
        support.infectionCardDeckRepository.updateCache(
            InfectionCardDeck(drawPile: ["chicago", "miami", "atlanta"], discardPile: ["washington"])
        )
        let status = await support.drawPlayerCardUseCase.execute(playerID: "Player1")
        XCTAssertEqual(status, .playing)
        // 感染率が1つ上がる
        XCTAssertEqual(support.infectionStateRepository.load()?.infectionRatePosition, 2)
        // 山札の底 atlanta に3個
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 3)
        // エピデミックカードは手札に入らず、都市カードだけ入る
        XCTAssertEqual(support.playerStateRepository.getPlayerState(from: "Player1")?.hand, ["atlanta"])
        // intensify: 捨て札（washington, atlanta）が山札の上に来て、捨て札は空
        let deck = support.infectionCardDeckRepository.load()
        XCTAssertEqual(deck?.discardPile, [])
        XCTAssertEqual(Set(deck?.drawPile.prefix(2) ?? []), ["washington", "atlanta"])
        XCTAssertEqual(Array(deck?.drawPile.suffix(2) ?? []), ["chicago", "miami"])
    }

    func testDrawInfectionCardsByRate() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "tokyo", hand: [])])
        // 感染率位置1 = 2枚
        support.infectionCardDeckRepository.updateCache(
            InfectionCardDeck(drawPile: ["atlanta", "chicago", "miami"])
        )
        let status = await support.drawInfectionCardUseCase.execute()
        XCTAssertEqual(status, .playing)
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 1)
        XCTAssertEqual(support.cityStateRepository.load()?["chicago"]?.cubes[.blue], 1)
        XCTAssertEqual(support.cityStateRepository.load()?["miami"]?.cubes[.yellow], 0)
    }
}
