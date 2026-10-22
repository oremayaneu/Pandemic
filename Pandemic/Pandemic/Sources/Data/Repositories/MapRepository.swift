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
}
