import SwiftUI

final class DiscoverCureUseCase {
    // MARK: - Dependency

    private let cityStateRepository: CityStateRepository
    private let curesStateRepository: CuresStateRepository

    // MARK: - Initialization

    init(
        cityStateRepository: CityStateRepository = .shared,
        curesStateRepository: CuresStateRepository = .shared
    ) {
        self.cityStateRepository = cityStateRepository
        self.curesStateRepository = curesStateRepository
    }

    // MARK: - Execute
    /// 治療薬を発見し、勝利条件の判定を行う
    func execute(color: VirusColor) {
        // キューブがなければ根絶
        guard let cityStates = cityStateRepository.load() else { return }
        var usedCubes = 0
        for cityState in cityStates.values {
            usedCubes += cityState.cubes[color] ?? 0
        }
        if usedCubes == 0 {
            curesStateRepository.eradicateCure(of: color)
        } else {
            curesStateRepository.discoverCure(of: color)
        }

        if curesStateRepository.isAllDiscovered {
            // 勝利
            NotificationCenter.default.post(
                name: Notification.Name("GameSet"),
                object: self,
                userInfo: ["status": GameStatus.won, "reason": "治療薬を全て発見した"]
            )
        }
    }
}
