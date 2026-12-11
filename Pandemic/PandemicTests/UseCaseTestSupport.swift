import Foundation
@testable import Pandemic

/// 隔離された Repository 群と、それらを共有する UseCase 群を組み立てる
final class UseCaseTestSupport {
    let mapRepository = MapRepository()
    let playerRepository = PlayerRepository(dataSource: makeTestDataSource())
    let playerStateRepository = PlayerStateRepository(dataSource: makeTestDataSource())
    let cityStateRepository = CityStateRepository(dataSource: makeTestDataSource())
    let curesStateRepository = CuresStateRepository(dataSource: makeTestDataSource())
    let outbreakStateRepository = OutbreakStateRepository(dataSource: makeTestDataSource())
    let infectionStateRepository = InfectionStateRepository(dataSource: makeTestDataSource())
    let infectionCardDeckRepository = InfectionCardDeckRepository(dataSource: makeTestDataSource())
    let playerCardDeckRepository = PlayerCardDeckRepository(dataSource: makeTestDataSource())
    let gameLogRepository = GameLogRepository(dataSource: makeTestDataSource())

    init() {
        gameLogRepository.updateCache([])
        outbreakStateRepository.updateCache(OutbreakState())
        infectionStateRepository.updateCache(InfectionState())
        curesStateRepository.updateCache(CuresState())
    }

    var checkGameStatusUseCase: CheckGameStatusUseCase {
        CheckGameStatusUseCase(
            playerCardDeckRepository: playerCardDeckRepository,
            cityStateRepository: cityStateRepository,
            outbreakStateRepository: outbreakStateRepository,
            curesStateRepository: curesStateRepository
        )
    }

    var setVirusCubeUseCase: SetVirusCubeUseCase {
        SetVirusCubeUseCase(
            mapRepository: mapRepository,
            playerRepository: playerRepository,
            playerStateRepository: playerStateRepository,
            cityStateRepository: cityStateRepository,
            curesStateRepository: curesStateRepository,
            outbreakStateRepository: outbreakStateRepository,
            gameLogRepository: gameLogRepository,
            checkGameStatusUseCase: checkGameStatusUseCase
        )
    }

    var removeVirusCubeUseCase: RemoveVirusCubeUseCase {
        RemoveVirusCubeUseCase(
            mapRepository: mapRepository,
            cityStateRepository: cityStateRepository,
            curesStateRepository: curesStateRepository,
            gameLogRepository: gameLogRepository
        )
    }

    var discoverCureUseCase: DiscoverCureUseCase {
        DiscoverCureUseCase(
            playerRepository: playerRepository,
            playerStateRepository: playerStateRepository,
            cityStateRepository: cityStateRepository,
            curesStateRepository: curesStateRepository,
            gameLogRepository: gameLogRepository,
            removeVirusCubeUseCase: removeVirusCubeUseCase,
            checkGameStatusUseCase: checkGameStatusUseCase
        )
    }

    var drawPlayerCardUseCase: DrawPlayerCardUseCase {
        DrawPlayerCardUseCase(
            mapRepository: mapRepository,
            playerCardDeckRepository: playerCardDeckRepository,
            playerStateRepository: playerStateRepository,
            infectionStateRepository: infectionStateRepository,
            infectionCardDeckRepository: infectionCardDeckRepository,
            gameLogRepository: gameLogRepository,
            setVirusCubeUseCase: setVirusCubeUseCase,
            checkGameStatusUseCase: checkGameStatusUseCase
        )
    }

    var drawInfectionCardUseCase: DrawInfectionCardUseCase {
        DrawInfectionCardUseCase(
            mapRepository: mapRepository,
            infectionStateRepository: infectionStateRepository,
            infectionCardDeckRepository: infectionCardDeckRepository,
            gameLogRepository: gameLogRepository,
            setVirusCubeUseCase: setVirusCubeUseCase
        )
    }

    /// 全48都市の初期状態をセットする。overrides で都市ごとのキューブ数を上書きできる
    func setUpCityStates(overrides: [String: [VirusColor: Int]] = [:]) {
        var states: [String: CityState] = [:]
        for city in mapRepository.getAllCities() {
            states[city.id] = CityState(cityId: city.id, cubes: overrides[city.id])
        }
        cityStateRepository.updateCache(states)
    }

    func setUpPlayers(_ players: [(id: String, role: PlayerRole, cityID: String, hand: [String])]) {
        playerRepository.updateCache(players.map { Player(id: $0.id, role: $0.role) })
        var states: [String: PlayerState] = [:]
        for player in players {
            states[player.id] = PlayerState(playerId: player.id, hand: player.hand, currentCityId: player.cityID)
        }
        playerStateRepository.updateCache(states)
    }
}
