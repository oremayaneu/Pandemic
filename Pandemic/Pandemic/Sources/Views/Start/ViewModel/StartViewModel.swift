import Combine
import Foundation

class StartViewModel: ObservableObject {
    // MARK: - Enum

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

    // MARK: - Initialization

    init(
        playerRepository: PlayerRepository? = nil,
        playerCardDeckRepository: PlayerCardDeckRepository? = nil,
        infectionCardDeckRepository: InfectionCardDeckRepository? = nil
    ) {
        self.playerRepository = playerRepository ?? PlayerRepository()
        self.playerCardDeckRepository = playerCardDeckRepository ?? PlayerCardDeckRepository()
        self.infectionCardDeckRepository = infectionCardDeckRepository ?? InfectionCardDeckRepository()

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

        initializeGame(playerCount: playerCount, roles: selectedRoles, difficulty: difficulty)
        isNavigatingToGame = true
    }

    func toolButtonTapped() {
        showRoleInfo.toggle()
    }

    func resumeGameButtonTapped() {
        // TODO: セーブデータを読み込んでゲーム再開
        isNavigatingToGame = true
    }

    // MARK: - Private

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

    private func initializeGame(playerCount: Int, roles: [PlayerRole], difficulty: Difficulty) {
        // TODO: 全てのDBを初期化

        var players: [Player] = []
        for (index, role) in roles.enumerated() {
            let player = Player(id: String("Player\(index + 1)"), role: role)
            players.append(player)
        }

        playerRepository.save(players)

        // TODO: プレイヤーカードデッキ初期化
        // TODO: 感染カードデッキ初期化
        // TODO: 初期感染処理
    }

    private func checkGameInProgress() {
        // TODO: ゲーム状態がUserDefaultsに保存されているかチェック
        hasGameInProgress = false
    }
}
