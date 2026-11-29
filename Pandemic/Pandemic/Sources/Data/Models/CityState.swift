enum RemoveCubeNum {
    case none
    case one
    case all
}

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

    func setCubeState(color: VirusColor, num: Int) -> Self? {
        guard let cubeNum = cubes[color] else { return nil }

        var newCubes = cubes
        newCubes[color] = min(cubeNum + num, 3) // 同色キューブは上限3個

        return CityState(
            cityId: cityId,
            cubes: newCubes,
            hasResearchStation: hasResearchStation
        )
    }

    func removeCubeState(color: VirusColor, num: RemoveCubeNum) -> Self? {
        guard let cubeNum = cubes[color],
              cubeNum > 0
        else { return nil }

        var newCubes = cubes
        newCubes[color] = switch num {
        case .all: 0
        case .one: cubeNum - 1
        case .none: cubeNum
        }

        return CityState(
            cityId: cityId,
            cubes: newCubes,
            hasResearchStation: hasResearchStation
        )
    }
}
