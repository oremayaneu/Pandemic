import Combine
import Foundation

final class StartViewModel: ObservableObject {
    // MARK: - Enum

    enum Tab {
        case new
        case resume
    }

    enum Difficulty: Hashable {
        case beginner
        case standard
        case heroic

        var epidemicCardCount: Int {
            switch self {
            case .beginner:
                return 4
            case .standard:
                return 5
            case .heroic:
                return 6
            }
        }
    }

    // MARK: - State

    @Published var selectedTab: Tab = .new
    @Published var selectedPlayerCount: Int?
    @Published var selectedDifficulty: Difficulty?
    @Published var selectedRoles: [PlayerRole] = []
    @Published var isReadyToStart: Bool = false
    @Published var isNavigatingToGame: Bool = false
    @Published var showRoleInfo: Bool = false
    @Published var hasGameInProgress: Bool = false

    // MARK: - Dependency

    private let playerRepository: PlayerRepository
    private let playerCardDeckRepository: PlayerCardDeckRepository
    private let infectionCardDeckRepository: InfectionCardDeckRepository
    private let playerStateRepository: PlayerStateRepository
    private let cityStateRepository: CityStateRepository
    private let outbreakStateRepository: OutbreakStateRepository
    private let infectionStateRepository: InfectionStateRepository
    private let curesStateRepository: CuresStateRepository
    private let currentTurnRepository: CurrentTurnRepository
    private let mapRepository: MapRepository

    private let deleteGameStateUseCase: DeleteGameStateUseCase
    private let saveGameStateUseCase: SaveGameStateUseCase

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        playerRepository: PlayerRepository = .shared,
        playerCardDeckRepository: PlayerCardDeckRepository = .shared,
        infectionCardDeckRepository: InfectionCardDeckRepository = .shared,
        playerStateRepository: PlayerStateRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        outbreakStateRepository: OutbreakStateRepository = .shared,
        infectionStateRepository: InfectionStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
        currentTurnRepository: CurrentTurnRepository = .shared,
        deleteGameStateUseCase: DeleteGameStateUseCase = DeleteGameStateUseCase(),
        saveGameStateUseCase: SaveGameStateUseCase = SaveGameStateUseCase()
    ) {
        self.mapRepository = mapRepository
        self.playerRepository = playerRepository
        self.playerCardDeckRepository = playerCardDeckRepository
        self.infectionCardDeckRepository = infectionCardDeckRepository
        self.playerStateRepository = playerStateRepository
        self.cityStateRepository = cityStateRepository
        self.outbreakStateRepository = outbreakStateRepository
        self.infectionStateRepository = infectionStateRepository
        self.curesStateRepository = curesStateRepository
        self.currentTurnRepository = currentTurnRepository

        self.deleteGameStateUseCase = deleteGameStateUseCase
        self.saveGameStateUseCase = saveGameStateUseCase

        checkGameInProgress()
    }

    // MARK: - Action

    func selectPlayerCount(_ count: Int) {
        selectedPlayerCount = count
        assignRandomRoles(for: count)
        updateReadyState()
    }

    func selectDifficulty(_ difficulty: Difficulty) {
        selectedDifficulty = difficulty
        updateReadyState()
    }

    func selectRole(for playerIndex: Int, role: PlayerRole) {
        selectedRoles[playerIndex] = role
        updateReadyState()
    }

    func randomizeRolesButtonTapped() {
        guard let playerCount = selectedPlayerCount else { return }
        assignRandomRoles(for: playerCount)
    }

    func startGameButtonTapped() {
        guard isReadyToStart else { return }
        guard let playerCount = selectedPlayerCount,
              let difficulty = selectedDifficulty
        else { return }

        guard initializeGame(playerCount: playerCount, roles: selectedRoles, difficulty: difficulty) else { return }
        isNavigatingToGame = true
    }

    func toolButtonTapped() {
        showRoleInfo.toggle()
    }

    func resumeGameButtonTapped() {
        isNavigatingToGame = true
    }

    func getSaveGameInfo() -> (playerCount: Int, currentTurn: String, outbreakCount: Int)? {
        guard let playerStates = playerStateRepository.load() else { return nil }
        guard let currentTurn = currentTurnRepository.load() else { return nil }
        guard let outbreakState = outbreakStateRepository.load() else { return nil }

        let playerCount = playerStates.count
        let currentPlayerName = currentTurn.currentPlayerId
        let outbreakCount = outbreakState.outbreakCount

        return (playerCount: playerCount, currentTurn: currentPlayerName, outbreakCount: outbreakCount)
    }

    /// ゲーム離脱時に判定を行い、ゲームデータがない場合は新規タブに遷移
    func dismissHandler() {
        checkGameInProgress()
        if !hasGameInProgress {
            selectedTab = .new
        }
    }

    // MARK: - Private

    private func checkGameInProgress() {
        let hasCurrentTurn = currentTurnRepository.load() != nil
        let hasPlayerStates = playerStateRepository.load() != nil
        hasGameInProgress = hasCurrentTurn && hasPlayerStates
    }

    private func assignRandomRoles(for count: Int) {
        var availableRoles = PlayerRole.allCases
        selectedRoles = []
        for _ in 0..<count {
            if let randomRole = availableRoles.randomElement() {
                selectedRoles.append(randomRole)
                availableRoles.removeAll { $0 == randomRole }
            }
        }
        updateReadyState()
    }

    private func updateReadyState() {
        let hasPlayerCount = selectedPlayerCount != nil
        let hasDifficulty = selectedDifficulty != nil
        let hasAllRoles = !selectedRoles.isEmpty && selectedRoles.count == selectedPlayerCount ?? 0
        let rolesAreUnique = allRolesAreUnique(selectedRoles)
        isReadyToStart = hasPlayerCount && hasDifficulty && hasAllRoles && rolesAreUnique
    }

    private func allRolesAreUnique(_ roles: [PlayerRole]) -> Bool {
        return roles.count == Set(roles).count
    }

    /// 新規ゲームを開始する。初期感染に失敗した場合は false を返す
    private func initializeGame(playerCount: Int, roles: [PlayerRole], difficulty: Difficulty) -> Bool {
        // 異常な人数・役割では既存セーブを消さずに開始を中止する
        guard Self.isValidSetup(playerCount: playerCount, roles: roles) else { return false }

        clearAllRepositories()
        setupBoard()
        // 初期感染に失敗した場合は不整合な状態を保存せずに中止する
        guard setupInitialInfection() else { return false }
        buildPlayerCardDeck()
        setupPlayersAndFirstPlayer()
        saveGameStateUseCase.execute()
        return true
    }

    // MARK: - Setup Steps

    private func clearAllRepositories() {
        deleteGameStateUseCase.execute()
    }

    private func setupBoard() {
        // OutbreakState = 0
        let outbreakState = OutbreakState(outbreakCount: 0)
        outbreakStateRepository.updateCache(outbreakState)

        // InfectionState = 位置1（2枚引く）
        let infectionState = InfectionState(infectionRatePosition: 1)
        infectionStateRepository.updateCache(infectionState)

        // 全都市のキューブ・治療薬初期化 & アトランタに研究施設
        setupCitiesAndCures()
    }

    private func setupCitiesAndCures() {
        let allCities = mapRepository.getAllCities()

        var cityStates: [String: CityState] = [:]
        for city in allCities {
            var cityState = CityState(cityId: city.id)
            if city.id == "atlanta" {
                cityState.hasResearchStation = true
            }
            cityStates[city.id] = cityState
        }

        cityStateRepository.updateCache(cityStates)

        let curesState = CuresState()
        curesStateRepository.updateCache(curesState)
    }

    /// 初期感染を配置する。カード不足などの異常時は false を返し、呼び出し側で開始を中止する
    private func setupInitialInfection() -> Bool {
        // 感染カード48枚シャッフル
        let allCities = mapRepository.getAllCities()
        var infectionCards = allCities.map { $0.id }.shuffled()

        // 初期感染3ラウンド（3→2→1個）
        var cityStatesToUpdate = cityStateRepository.load() ?? [:]
        var drawnCards: [String] = []

        for round in 1...3 {
            let cubeCount = 4 - round
            for _ in 0..<3 {
                guard !infectionCards.isEmpty else {
                    return false
                }

                let cityId = infectionCards.removeFirst()
                drawnCards.append(cityId)

                guard var cityState = cityStatesToUpdate[cityId] else {
                    return false
                }
                let currentCubes = cityState.cubes[.blue, default: 0] +
                                  cityState.cubes[.yellow, default: 0] +
                                  cityState.cubes[.black, default: 0] +
                                  cityState.cubes[.red, default: 0]
                guard currentCubes + cubeCount <= 3 else {
                    return false
                }

                let city = allCities.first { $0.id == cityId }
                let color = city?.color ?? .blue
                cityState.cubes[color, default: 0] += cubeCount
                cityStatesToUpdate[cityId] = cityState
            }
        }

        cityStateRepository.updateCache(cityStatesToUpdate)

        // 感染捨て札へ9枚配置 & デッキに残り39枚配置
        let infectionDeck = InfectionCardDeck(
            drawPile: infectionCards,
            discardPile: drawnCards
        )
        infectionCardDeckRepository.updateCache(infectionDeck)
        return true
    }

    private func buildPlayerCardDeck() {
        let allCities = mapRepository.getAllCities()
        let selectedPlayerCount = selectedPlayerCount ?? 2
        let difficulty = selectedDifficulty ?? .standard

        // 都市カード48枚 + イベントカード5枚をシャッフル
        var cards: [String] = allCities.map { $0.id }
        cards.append(contentsOf: ["event_airlift", "event_government_grant", "event_forecast",
                                   "event_resilient_population", "event_one_quiet_night"])
        cards.shuffle()

        // 初期手札を配布
        let handSize = selectedPlayerCount == 2 ? 4 : (selectedPlayerCount == 3 ? 3 : 2)
        var playerHands: [String: [String]] = [:]
        for i in 0..<selectedPlayerCount {
            let playerId = "Player\(i + 1)"
            var hand: [String] = []
            for _ in 0..<handSize {
                if !cards.isEmpty {
                    hand.append(cards.removeFirst())
                }
            }
            playerHands[playerId] = hand
        }

        // 残りカードをエピデミック枚数と同数の束に均等分割
        let epidemicCount = difficulty.epidemicCardCount
        var bundles: [[String]] = Array(repeating: [], count: epidemicCount)
        var bundleIndex = 0
        while !cards.isEmpty {
            bundles[bundleIndex].append(cards.removeFirst())
            bundleIndex = (bundleIndex + 1) % epidemicCount
        }

        // 各束にエピデミック1枚を追加してシャッフル
        var playerDeck: [String] = []
        let epidemicCards = (1...epidemicCount).map { "epidemic_\($0)" }

        for (index, var bundle) in bundles.enumerated() {
            bundle.append(epidemicCards[index])
            bundle.shuffle()
            playerDeck.append(contentsOf: bundle)
        }

        // プレイヤーカード保存
        let playerCardDeck = PlayerCardDeck(drawPile: playerDeck, discardPile: [])
        playerCardDeckRepository.updateCache(playerCardDeck)

        // プレイヤーの手札を PlayerStateRepository に保存
        var playerStates: [String: PlayerState] = [:]
        for (playerId, hand) in playerHands {
            playerStates[playerId] = PlayerState(playerId: playerId, hand: hand, currentCityId: "")
        }
        playerStateRepository.updateCache(playerStates)
    }

    private func setupPlayersAndFirstPlayer() {
        let selectedPlayerCount = selectedPlayerCount ?? 2

        // 全駒をアトランタに配置
        var playerStates = playerStateRepository.load() ?? [:]
        for i in 0..<selectedPlayerCount {
            let playerId = "Player\(i + 1)"
            if var playerState = playerStates[playerId] {
                playerState.currentCityId = "atlanta"
                playerStates[playerId] = playerState
            }
        }
        playerStateRepository.updateCache(playerStates)

        // 先手決定
        let firstPlayerId = determineFirstPlayer()
        let currentTurn = CurrentTurn(
            currentPlayerId: firstPlayerId,
            phase: .action,
            actionCount: 1
        )
        currentTurnRepository.updateCache(currentTurn)

        // プレイヤー情報を保存
        savePlayerRepository()
    }

    private func determineFirstPlayer() -> String {
        // RULES.md §3.4: 初期手札の都市カードで最大人口値を持つプレイヤーが先手
        // イベントカードは比較対象にしない。同値の場合は若いプレイヤー番号を優先する
        let playerStates = playerStateRepository.load() ?? [:]
        let selectedPlayerCount = selectedPlayerCount ?? 2

        var firstPlayerId = "Player1"
        var maxPopulation = -1
        for i in 0..<selectedPlayerCount {
            let playerId = "Player\(i + 1)"
            let hand = playerStates[playerId]?.hand ?? []
            let population = hand
                .compactMap { mapRepository.getCity(cityID: $0)?.population }
                .max() ?? -1
            if population > maxPopulation {
                maxPopulation = population
                firstPlayerId = playerId
            }
        }
        return firstPlayerId
    }

    private func savePlayerRepository() {
        var players: [Player] = []
        for (index, role) in selectedRoles.enumerated() {
            let player = Player(id: "Player\(index + 1)", role: role)
            players.append(player)
        }
        playerRepository.updateCache(players)
        playerRepository.save()
    }
}

// MARK: - Setup Validation

extension StartViewModel {
    /// 人数が2〜4人で、役割が人数分あり重複していないか
    static func isValidSetup(playerCount: Int, roles: [PlayerRole]) -> Bool {
        guard (2...4).contains(playerCount) else { return false }
        return roles.count == playerCount && Set(roles).count == roles.count
    }
}
