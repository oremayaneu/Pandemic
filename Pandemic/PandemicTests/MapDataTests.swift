import XCTest
@testable import Pandemic

/// map_data.json の整合性（RULES.md §16.2 不変条件）を確認する
final class MapDataTests: XCTestCase {
    private let repository = MapRepository()

    func testCityCountIs48() {
        XCTAssertEqual(repository.getAllCities().count, 48)
    }

    func testCityIDsAreUnique() {
        let ids = repository.getAllCities().map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testEachColorHas12Cities() {
        let cities = repository.getAllCities()
        for color in VirusColor.allCases {
            XCTAssertEqual(cities.filter { $0.color == color }.count, 12, "\(color)")
        }
    }

    func testAllCitiesHavePopulation() {
        for city in repository.getAllCities() {
            XCTAssertGreaterThan(city.population, 0, city.id)
        }
    }

    func testCoordinatesAreWithinRange() {
        for city in repository.getAllCities() {
            XCTAssertTrue((0...1).contains(city.x), city.id)
            XCTAssertTrue((0...1).contains(city.y), city.id)
        }
    }

    func testEdgesReferenceExistingCities() {
        let ids = Set(repository.getAllCities().map(\.id))
        for edge in repository.getAllEdges() {
            XCTAssertTrue(ids.contains(edge.fromCityID), edge.id)
            XCTAssertTrue(ids.contains(edge.toCityID), edge.id)
        }
    }

    func testEdgesHaveNoSelfReferenceOrDuplicates() {
        var pairs = Set<String>()
        for edge in repository.getAllEdges() {
            XCTAssertNotEqual(edge.fromCityID, edge.toCityID, edge.id)
            let pair = [edge.fromCityID, edge.toCityID].sorted().joined(separator: "-")
            XCTAssertFalse(pairs.contains(pair), pair)
            pairs.insert(pair)
        }
    }

    func testAdjacencyIsSymmetric() {
        for city in repository.getAllCities() {
            for adjacent in repository.getAdjacentCities(cityID: city.id) {
                let reverse = repository.getAdjacentCities(cityID: adjacent.id).map(\.id)
                XCTAssertTrue(reverse.contains(city.id), "\(city.id) -> \(adjacent.id)")
            }
        }
    }

    func testEveryCityHasAdjacentCity() {
        for city in repository.getAllCities() {
            XCTAssertFalse(repository.getAdjacentCities(cityID: city.id).isEmpty, city.id)
        }
    }
}
