import XCTest
@testable import Pandemic

final class PlayerStateTests: XCTestCase {

    // 回帰テスト: 危機管理官の保管イベントカードが
    // カードを引く・捨てる操作で消失しないこと (Issue #2)
    func testExtraCardPreservedOnGetCard() {
        let state = PlayerState(playerId: "Player1", hand: ["atlanta"], currentCityId: "atlanta", extraCardID: "forecast")
        let next = state.getCard(cardID: "chicago")
        XCTAssertEqual(next.hand, ["atlanta", "chicago"])
        XCTAssertEqual(next.extraCardID, "forecast")
    }

    func testExtraCardPreservedOnDiscardCard() {
        let state = PlayerState(playerId: "Player1", hand: ["atlanta", "chicago"], currentCityId: "atlanta", extraCardID: "forecast")
        let next = state.discardCard(cardID: "atlanta")
        XCTAssertEqual(next.hand, ["chicago"])
        XCTAssertEqual(next.extraCardID, "forecast")
    }

    func testDiscardExtraCardClearsOnlyMatchingCard() {
        let state = PlayerState(playerId: "Player1", hand: [], currentCityId: "atlanta", extraCardID: "forecast")
        XCTAssertNil(state.discardExtraCard(cardID: "forecast").extraCardID)
        XCTAssertEqual(state.discardExtraCard(cardID: "airlift").extraCardID, "forecast")
    }
}
