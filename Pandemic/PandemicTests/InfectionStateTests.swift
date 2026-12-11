import XCTest
@testable import Pandemic

final class InfectionStateTests: XCTestCase {

    func testIncreaseRate() {
        var state = InfectionState(infectionRatePosition: 1)
        state.increaseRate()
        XCTAssertEqual(state.infectionRatePosition, 2)
    }

    // 回帰テスト: 最終位置を超えて進まないこと (Issue #22)
    func testIncreaseRateDoesNotExceedMaxPosition() {
        var state = InfectionState(infectionRatePosition: InfectionRateTable.maxPosition)
        state.increaseRate()
        XCTAssertEqual(state.infectionRatePosition, InfectionRateTable.maxPosition)
        XCTAssertGreaterThan(InfectionRateTable.rate(at: state.infectionRatePosition), 0)
    }
}
