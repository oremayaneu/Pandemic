import Foundation

final class CheckGameStatusUseCase {
    // MARK: - Enum

    enum GameEndContext {
        case afterCureDiscovery
        case afterCubePlacement
        case afterOutbreak
        case beforePlayerCardDraw
        case onResume // ゲーム再開時。山札枚数判定はスキップ
    }

    // MARK: - Dependency

    private let playerCardDeckRepository: PlayerCardDeckRepository
    private let cityStateRepository: CityStateRepository
    private let outbreakStateRepository: OutbreakStateRepository
    private let curesStateRepository: CuresStateRepository

    // MARK: - Initialization

    init(
        playerCardDeckRepository: PlayerCardDeckRepository = .shared,
        cityStateRepository: CityStateRepository = .shared,
        outbreakStateRepository: OutbreakStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared,
    ) {
        self.playerCardDeckRepository = playerCardDeckRepository
        self.cityStateRepository = cityStateRepository
        self.outbreakStateRepository = outbreakStateRepository
        self.curesStateRepository = curesStateRepository
    }

    // MARK: - Execute
    /// contextに応じたゲーム勝敗判定ロジックを実行する
    @discardableResult
    func execute(context: GameEndContext, needsNotification: Bool = true) -> GameStatus {
        switch context {
        case .afterCureDiscovery:
            return checkCureDiscovery(needsNotification)
        case .afterCubePlacement:
            return checkCubePlacement(needsNotification)
        case .afterOutbreak:
            return checkOutbreak(needsNotification)
        case .beforePlayerCardDraw:
            return checkPlayerCardDraw(needsNotification)
        case .onResume:
            guard checkCureDiscovery(needsNotification) == .playing else { return .won }
            guard checkCubePlacement(needsNotification) == .playing,
                  checkOutbreak(needsNotification) == .playing
            else { return .lost }
            return .playing
        }
    }

    // MARK: - Private

    private func checkCureDiscovery(_ needsNotification: Bool) -> GameStatus {
        if curesStateRepository.isAllDiscovered {
            if needsNotification {
                NotificationCenter.default.post(
                    name: Notification.Name("GameSet"),
                    object: self,
                    userInfo: ["status": GameStatus.won, "reason": "治療薬を全て発見した"]
                )
            }
            return .won
        } else {
            return .playing
        }
    }

    private func checkCubePlacement(_ needsNotification: Bool) -> GameStatus {
        guard let cityStates = cityStateRepository.load() else { return .playing }

        var usedCubes: [VirusColor: Int] = [:]
        for color in VirusColor.allCases {
            usedCubes[color] = 0
        }

        for cityState in cityStates.values {
            for (color, count) in cityState.cubes {
                usedCubes[color, default: 0] += count
            }
        }

        if usedCubes.allSatisfy({ _, num in num <= 24}) {
            return .playing
        } else {
            if needsNotification {
                NotificationCenter.default.post(
                    name: Notification.Name("GameSet"),
                    object: self,
                    userInfo: ["status": GameStatus.lost, "reason": "ウイルスキューブが不足した"]
                )
            }
            return .lost
        }
    }

    private func checkOutbreak(_ needsNotification: Bool) -> GameStatus {
        guard let outbreakCount = outbreakStateRepository.load()?.outbreakCount else { return .playing}

        if outbreakCount >= 8 {
            if needsNotification {
                NotificationCenter.default.post(
                    name: Notification.Name("GameSet"),
                    object: self,
                    userInfo: ["status": GameStatus.lost, "reason": "アウトブレイクの回数が8回に到達した"]
                )
            }
            return .lost
        } else {
            return .playing
        }
    }

    /// カードドロー直前に判定を行う
    private func checkPlayerCardDraw(_ needsNotification: Bool) -> GameStatus {
        guard let playerCardDrawPile = playerCardDeckRepository.load()?.drawPile else { return .playing }

        if playerCardDrawPile.count < 2 {
            if needsNotification {
                NotificationCenter.default.post(
                    name: Notification.Name("GameSet"),
                    object: self,
                    userInfo: ["status": GameStatus.lost, "reason": "プレイヤーカードが不足した"]
                )
            }
            return .lost
        } else {
            return .playing
        }
    }
}
