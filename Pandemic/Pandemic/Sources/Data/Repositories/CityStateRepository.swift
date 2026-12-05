import Combine

class CityStateRepository {
    // MARK: - Singleton

    static let shared = CityStateRepository()

    // MARK: - Property

    private var cachedStates: [String: CityState]?

    // MARK: - Publisher

    private let stateSubject = CurrentValueSubject<[String: CityState]?, Never>(nil)

    var statePublisher: AnyPublisher<[String: CityState]?, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Dependency

    private let dataSource: UserDefaultsDataSource<[String: CityState]>

    // MARK: - Initialization

    init(dataSource: UserDefaultsDataSource<[String: CityState]>? = nil) {
        self.dataSource = dataSource ?? UserDefaultsDataSource(key: "cityStates")
    }

    // MARK: - Action

    func updateCache(_ states: [String: CityState]) {
        cachedStates = states
        stateSubject.send(states)
    }

    func save() {
        guard let cachedStates else { return }
        dataSource.save(cachedStates)
    }

    func load() -> [String: CityState]? {
        if let cached = cachedStates {
            return cached
        }
        let loaded = dataSource.load()
        cachedStates = loaded
        return loaded
    }

    func delete() {
        dataSource.delete()
        cachedStates = nil
        stateSubject.send(nil)
    }

    /// 調査基地がある都市IDを返す
    func getResearchStationCityIDs() -> [String] {
        guard let cachedStates else { return [] }

        var IDs: [String] = []
        for (id, state) in cachedStates {
            if state.hasResearchStation {
                IDs += [id]
            }
        }
        return IDs
    }

    func buildResearchStation(buildCityID: String, removeCityID: String? = nil) {
        guard let cachedStates else { return }
        var newStates = cachedStates
        if let removeCityID {
            newStates[removeCityID]?.hasResearchStation = false
        }
        newStates[buildCityID]?.hasResearchStation = true
        updateCache(newStates)
    }

    // キューブを配置
    /// parameter: 都市ID, キューブ色, 数
    /// return: outbreakが起こるかどうか（衛生兵や検疫官の判定は呼び出し元で行う）
    func setVirusCube(in cityID: String, color: VirusColor, num: Int) -> Bool {
        guard let cachedStates,
              let state = cachedStates[cityID],
              let cubeNum = state.cubes[color]
        else { return false }

        let isOutbreak = (cubeNum + num) > 3

        var newStates = cachedStates
        newStates[cityID] = state.setCubeState(color: color, num: num)
        updateCache(newStates)

        return isOutbreak
    }

    func removeVirusCube(in cityID: String, color: VirusColor, num: RemoveCubeNum) {
        guard let cachedStates,
              let state = cachedStates[cityID],
              let newState = state.removeCubeState(color: color, num: num)
        else { return }
        var newStates = cachedStates
        newStates[cityID] = newState
        updateCache(newStates)
    }

    func getRemainingCubeNum(of color: VirusColor) -> Int {
        guard let cachedStates else { return 0 }
        var num = 0
        for cityState in cachedStates.values {
            num += cityState.cubes[color] ?? 0
        }
        return 24 - num
    }
}
