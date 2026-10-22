import Foundation

class MapDataBundleDataSource {
    func loadMapData() -> MapData {
        guard let url = Bundle.main.url(forResource: "map_data", withExtension: "json") else {
            fatalError("map_data.json not found")
        }

        guard let data = try? Data(contentsOf: url) else {
            fatalError("Failed to load map_data.json")
        }

        let decoder = JSONDecoder()
        guard let mapData = try? decoder.decode(MapData.self, from: data) else {
            fatalError("Failed to decode map_data.json")
        }

        return mapData
    }
}

struct MapData: Codable {
    let cities: [City]
    let edges: [CityEdge]
}
