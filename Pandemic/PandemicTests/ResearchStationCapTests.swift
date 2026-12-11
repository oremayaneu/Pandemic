import XCTest
@testable import Pandemic

/// 回帰テスト（#29）: 調査基地の上限6がドメイン層で強制されること
final class ResearchStationCapTests: XCTestCase {
    private func makeRepository(stationCityIDs: [String]) -> CityStateRepository {
        let repository = CityStateRepository(dataSource: makeTestDataSource())
        var states: [String: CityState] = [:]
        for cityID in stationCityIDs + ["tokyo"] {
            states[cityID] = CityState(
                cityId: cityID,
                hasResearchStation: stationCityIDs.contains(cityID)
            )
        }
        repository.updateCache(states)
        return repository
    }

    func testSeventhStationWithoutRemovalIsRejected() {
        let six = ["atlanta", "chicago", "miami", "washington", "new_york", "montreal"]
        let repository = makeRepository(stationCityIDs: six)
        repository.buildResearchStation(buildCityID: "tokyo")
        XCTAssertEqual(Set(repository.getResearchStationCityIDs()), Set(six))
    }

    func testRelocationAtCapIsAllowed() {
        let six = ["atlanta", "chicago", "miami", "washington", "new_york", "montreal"]
        let repository = makeRepository(stationCityIDs: six)
        repository.buildResearchStation(buildCityID: "tokyo", removeCityID: "atlanta")
        let ids = Set(repository.getResearchStationCityIDs())
        XCTAssertEqual(ids.count, 6)
        XCTAssertTrue(ids.contains("tokyo"))
        XCTAssertFalse(ids.contains("atlanta"))
    }

    func testBuildBelowCapIsAllowed() {
        let repository = makeRepository(stationCityIDs: ["atlanta"])
        repository.buildResearchStation(buildCityID: "tokyo")
        XCTAssertEqual(Set(repository.getResearchStationCityIDs()), ["atlanta", "tokyo"])
    }
}
