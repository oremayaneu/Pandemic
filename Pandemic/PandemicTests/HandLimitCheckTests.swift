import XCTest
@testable import Pandemic

final class HandLimitCheckTests: XCTestCase {
    private let players = [
        Player(id: "Player1", role: .scientist),
        Player(id: "Player2", role: .medic)
    ]

    private func cards(_ count: Int) -> [PlayerCard] {
        (0..<count).map { PlayerCard(id: "city\($0)") }
    }

    func testFindsPlayerOverLimit() {
        let handList = ["Player1": cards(7), "Player2": cards(8)]
        let result = ActionBottomSheetViewModel.findPlayerWithExcessCard(
            players: players, handList: handList
        )
        XCTAssertEqual(result?.id, "Player2")
    }

    func testReturnsNilWhenAllWithinLimit() {
        let handList = ["Player1": cards(7), "Player2": cards(3)]
        XCTAssertNil(ActionBottomSheetViewModel.findPlayerWithExcessCard(
            players: players, handList: handList
        ))
    }

    /// 回帰テスト（#24）: 先のプレイヤーの手札データが欠落していても、
    /// 後続プレイヤーの超過を検知できること
    func testMissingHandDataDoesNotAbortCheck() {
        let handList = ["Player2": cards(8)]
        let result = ActionBottomSheetViewModel.findPlayerWithExcessCard(
            players: players, handList: handList
        )
        XCTAssertEqual(result?.id, "Player2")
    }
}
