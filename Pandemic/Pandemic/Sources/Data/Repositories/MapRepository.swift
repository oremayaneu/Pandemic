import Foundation

class MapRepository {
    // MARK: - Dependency

    private let dataSource: MapDataBundleDataSource

    // MARK: - Initialization

    init(dataSource: MapDataBundleDataSource? = nil) {
        self.dataSource = dataSource ?? MapDataBundleDataSource()
    }

    // MARK: - Action

    func getAllCities() -> [City] {
        dataSource.loadMapData().cities
    }

    func getAllEdges() -> [CityEdge] {
        dataSource.loadMapData().edges
    }

    func getAdjacentCities(cityID: String) -> [City] {
        let edges = getAllEdges()
        let toCities = edges
            .filter { $0.fromCityID == cityID }
            .compactMap { getCity(cityID: $0.toCityID) }
        let fromCities = edges
            .filter { $0.toCityID == cityID }
            .compactMap { getCity(cityID: $0.fromCityID) }
        return toCities + fromCities
    }

    // MARK: - Private

    private func getCity(cityID: String) -> City? {
        return getAllCities()
            .filter { $0.id == cityID }
            .first
    }
}
