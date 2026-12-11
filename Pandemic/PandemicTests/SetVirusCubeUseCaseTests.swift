import XCTest
@testable import Pandemic

final class SetVirusCubeUseCaseTests: XCTestCase {
    func testPlaceCube() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "atlanta", hand: [])])
        let status = await support.setVirusCubeUseCase.execute(cityID: "atlanta", color: .blue, num: 1)
        XCTAssertEqual(status, .playing)
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 1)
    }

    func testOutbreakSpreadsToAdjacentCities() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates(overrides: [
            "atlanta": [.blue: 3, .yellow: 0, .black: 0, .red: 0]
        ])
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "tokyo", hand: [])])
        let status = await support.setVirusCubeUseCase.execute(cityID: "atlanta", color: .blue, num: 1)
        XCTAssertEqual(status, .playing)
        XCTAssertEqual(support.outbreakStateRepository.load()?.outbreakCount, 1)
        // atlanta の隣接都市 chicago / miami / washington に1個ずつ
        for cityID in ["chicago", "miami", "washington"] {
            XCTAssertEqual(support.cityStateRepository.load()?[cityID]?.cubes[.blue], 1, cityID)
        }
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 3)
    }

    func testEradicatedColorPlacesNoCube() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.curesStateRepository.updateCache(CuresState(blue: .eradicated))
        let status = await support.setVirusCubeUseCase.execute(cityID: "atlanta", color: .blue, num: 1)
        XCTAssertEqual(status, .playing)
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 0)
    }

    func testQuarantineSpecialistProtectsCityAndNeighbors() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.setUpPlayers([(id: "Player1", role: .quarantineSpecialist, cityID: "atlanta", hand: [])])
        _ = await support.setVirusCubeUseCase.execute(cityID: "atlanta", color: .blue, num: 1)
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 0)
        _ = await support.setVirusCubeUseCase.execute(cityID: "chicago", color: .blue, num: 1)
        XCTAssertEqual(support.cityStateRepository.load()?["chicago"]?.cubes[.blue], 0)
    }

    func testMedicProtectsCityWhenCureDiscovered() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates()
        support.curesStateRepository.updateCache(CuresState(blue: .discovered))
        support.setUpPlayers([(id: "Player1", role: .medic, cityID: "atlanta", hand: [])])
        _ = await support.setVirusCubeUseCase.execute(cityID: "atlanta", color: .blue, num: 1)
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.blue], 0)
        // 未発見の色は保護されない
        _ = await support.setVirusCubeUseCase.execute(cityID: "atlanta", color: .yellow, num: 1)
        XCTAssertEqual(support.cityStateRepository.load()?["atlanta"]?.cubes[.yellow], 1)
    }

    func testEighthOutbreakLosesAndStops() async {
        let support = UseCaseTestSupport()
        support.setUpCityStates(overrides: [
            "atlanta": [.blue: 3, .yellow: 0, .black: 0, .red: 0]
        ])
        support.outbreakStateRepository.updateCache(OutbreakState(outbreakCount: 7))
        support.setUpPlayers([(id: "Player1", role: .scientist, cityID: "tokyo", hand: [])])
        let status = await support.setVirusCubeUseCase.execute(cityID: "atlanta", color: .blue, num: 1)
        XCTAssertEqual(status, .lost)
        XCTAssertEqual(support.outbreakStateRepository.load()?.outbreakCount, 8)
        // 敗北確定後は隣接都市へ広がらない
        XCTAssertEqual(support.cityStateRepository.load()?["chicago"]?.cubes[.blue], 0)
    }
}
