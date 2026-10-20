import Foundation

struct CityState: Codable {
    let cityId: String
    var cubes: [VirusColor: Int]
    var hasResearchStation: Bool

    init(
        cityId: String,
        cubes: [VirusColor: Int]? = nil,
        hasResearchStation: Bool = false
    ) {
        self.cityId = cityId
        self.cubes = cubes ?? Dictionary(
            uniqueKeysWithValues: VirusColor.allCases.map { ($0, 0) }
        )
        self.hasResearchStation = hasResearchStation
    }
}
