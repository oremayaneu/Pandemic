import XCTest
@testable import Pandemic

final class CuresStateTests: XCTestCase {

    func testInitiallyNothingDiscovered() {
        let state = CuresState()
        XCTAssertFalse(state.isAllDiscovered)
        XCTAssertTrue(state.getCureDiscoveredColors().isEmpty)
        for color in VirusColor.allCases {
            XCTAssertEqual(state.getStatus(color), .notDiscovered)
        }
    }

    func testDiscoverCure() {
        var state = CuresState()
        state.discoverCure(of: .blue)
        XCTAssertEqual(state.getStatus(.blue), .discovered)
        XCTAssertEqual(state.getCureDiscoveredColors(), [.blue])
        XCTAssertFalse(state.isAllDiscovered)
    }

    func testAllDiscoveredIncludesEradicated() {
        var state = CuresState()
        for color in VirusColor.allCases {
            state.discoverCure(of: color)
        }
        XCTAssertTrue(state.isAllDiscovered)
        state.eradicateCure(of: .red)
        XCTAssertEqual(state.getStatus(.red), .eradicated)
        XCTAssertTrue(state.isAllDiscovered)
        XCTAssertEqual(state.getCureDiscoveredColors().count, 4)
    }
}
