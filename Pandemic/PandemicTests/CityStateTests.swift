import XCTest
@testable import Pandemic

final class CityStateTests: XCTestCase {
    func testInitialStateHasNoCubes() {
        let state = CityState(cityId: "atlanta")
        for color in VirusColor.allCases {
            XCTAssertEqual(state.cubes[color], 0)
        }
        XCTAssertFalse(state.hasResearchStation)
    }

    func testSetCubeIncreasesCount() {
        let state = CityState(cityId: "atlanta")
        let updated = state.setCubeState(color: .blue, num: 2)
        XCTAssertEqual(updated?.cubes[.blue], 2)
        XCTAssertEqual(updated?.cubes[.red], 0)
    }

    func testSetCubeCapsAtThree() {
        let state = CityState(cityId: "atlanta", cubes: [.blue: 2, .yellow: 0, .black: 0, .red: 0])
        let updated = state.setCubeState(color: .blue, num: 3)
        XCTAssertEqual(updated?.cubes[.blue], 3)
    }

    func testSetCubePreservesResearchStation() {
        let state = CityState(cityId: "atlanta", hasResearchStation: true)
        let updated = state.setCubeState(color: .blue, num: 1)
        XCTAssertEqual(updated?.hasResearchStation, true)
    }

    func testRemoveOneCube() {
        let state = CityState(cityId: "atlanta", cubes: [.blue: 3, .yellow: 0, .black: 0, .red: 0])
        let updated = state.removeCubeState(color: .blue, num: .one)
        XCTAssertEqual(updated?.cubes[.blue], 2)
    }

    func testRemoveAllCubes() {
        let state = CityState(cityId: "atlanta", cubes: [.blue: 3, .yellow: 0, .black: 0, .red: 0])
        let updated = state.removeCubeState(color: .blue, num: .all)
        XCTAssertEqual(updated?.cubes[.blue], 0)
    }

    func testRemoveCubeFromEmptyReturnsNil() {
        let state = CityState(cityId: "atlanta")
        XCTAssertNil(state.removeCubeState(color: .blue, num: .one))
    }
}
