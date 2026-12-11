import XCTest
@testable import Pandemic

final class CityStateRepositoryTests: XCTestCase {
    private func makeRepository() -> CityStateRepository {
        let repository = CityStateRepository(dataSource: makeTestDataSource())
        repository.updateCache([
            "atlanta": CityState(cityId: "atlanta"),
            "chicago": CityState(cityId: "chicago", cubes: [.blue: 3, .yellow: 0, .black: 0, .red: 0])
        ])
        return repository
    }

    func testSetVirusCubeBelowLimitIsNotOutbreak() {
        let repository = makeRepository()
        XCTAssertFalse(repository.setVirusCube(in: "atlanta", color: .blue, num: 1))
        XCTAssertEqual(repository.load()?["atlanta"]?.cubes[.blue], 1)
    }

    func testSetVirusCubeBeyondLimitIsOutbreakAndCapsAtThree() {
        let repository = makeRepository()
        XCTAssertTrue(repository.setVirusCube(in: "chicago", color: .blue, num: 1))
        XCTAssertEqual(repository.load()?["chicago"]?.cubes[.blue], 3)
    }

    func testSetVirusCubeToUnknownCityReturnsFalse() {
        let repository = makeRepository()
        XCTAssertFalse(repository.setVirusCube(in: "nowhere", color: .blue, num: 1))
    }

    func testRemoveVirusCube() {
        let repository = makeRepository()
        repository.removeVirusCube(in: "chicago", color: .blue, num: .one)
        XCTAssertEqual(repository.load()?["chicago"]?.cubes[.blue], 2)
        repository.removeVirusCube(in: "chicago", color: .blue, num: .all)
        XCTAssertEqual(repository.load()?["chicago"]?.cubes[.blue], 0)
    }

    func testBuildResearchStationAndRelocate() {
        let repository = makeRepository()
        repository.buildResearchStation(buildCityID: "atlanta")
        XCTAssertEqual(repository.getResearchStationCityIDs(), ["atlanta"])
        repository.buildResearchStation(buildCityID: "chicago", removeCityID: "atlanta")
        XCTAssertEqual(repository.getResearchStationCityIDs(), ["chicago"])
    }
}
