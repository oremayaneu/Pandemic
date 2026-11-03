import Combine
import Foundation

class VirusCubeRemainingViewModel: ObservableObject {
    // MARK: - State

    @Published var blueCubesRemaining: Int = 24
    @Published var yellowCubesRemaining: Int = 24
    @Published var blackCubesRemaining: Int = 24
    @Published var redCubesRemaining: Int = 24

    // MARK: - Publisher

    private func subscribeToCityStateChanges() {
        cityStateRepository.statePublisher
            .compactMap { $0 }
            .sink { [weak self] cityStates in
                self?.updateCubesRemaining(cityStates)
            }
            .store(in: &cancellables)
    }

    // MARK: - Dependency

    private let cityStateRepository: CityStateRepository
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    init(cityStateRepository: CityStateRepository = .shared) {
        self.cityStateRepository = cityStateRepository
        updateCubesRemaining(self.cityStateRepository.load() ?? [:])
        subscribeToCityStateChanges()
    }

    // MARK: - Private

    private func updateCubesRemaining(_ cityStates: [String: CityState]) {
        var usedCubes: [VirusColor: Int] = [:]
        for color in VirusColor.allCases {
            usedCubes[color] = 0
        }

        for cityState in cityStates.values {
            for (color, count) in cityState.cubes {
                usedCubes[color, default: 0] += count
            }
        }

        blueCubesRemaining = 24 - (usedCubes[.blue] ?? 0)
        yellowCubesRemaining = 24 - (usedCubes[.yellow] ?? 0)
        blackCubesRemaining = 24 - (usedCubes[.black] ?? 0)
        redCubesRemaining = 24 - (usedCubes[.red] ?? 0)

        // TODO: キューブ不足の場合は敗北
    }
}
