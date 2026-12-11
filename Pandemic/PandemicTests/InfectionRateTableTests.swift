import XCTest
@testable import Pandemic

final class InfectionRateTableTests: XCTestCase {

    func testRatesPerPosition() {
        let expected = [2, 2, 2, 3, 3, 4, 4]
        for (index, rate) in expected.enumerated() {
            XCTAssertEqual(InfectionRateTable.rate(at: index + 1), rate)
        }
    }

    func testOutOfRangeReturnsZero() {
        XCTAssertEqual(InfectionRateTable.rate(at: 0), 0)
        XCTAssertEqual(InfectionRateTable.rate(at: 8), 0)
    }
}
