import XCTest
@testable import Pandemic

final class OutbreakStateTests: XCTestCase {
    func testInitialCountIsZero() {
        XCTAssertEqual(OutbreakState().outbreakCount, 0)
    }

    func testIncreaseCount() {
        var state = OutbreakState()
        state.increaseCount()
        state.increaseCount()
        XCTAssertEqual(state.outbreakCount, 2)
    }
}
