import Combine
import Foundation

class CuresDiscoveredViewModel: ObservableObject {
    // MARK: - State

    @Published var curesDiscovered: [VirusColor: CureStatus] = Dictionary(
        uniqueKeysWithValues: VirusColor.allCases.map { ($0, .notDiscovered) }
    )

    // MARK: - Publisher

    private func subscribeToCuresStateChanges() {
        curesStateRepository.statePublisher
            .compactMap { state -> [VirusColor: CureStatus]? in
                guard let state else { return nil }
                return [
                    .blue: state.blue,
                    .yellow: state.yellow,
                    .black: state.black,
                    .red: state.red
                ]
            }
            .assign(to: &$curesDiscovered)
    }

    // MARK: - Dependency

    private let curesStateRepository: CuresStateRepository

    // MARK: - Initialization

    init(curesStateRepository: CuresStateRepository = .shared) {
        self.curesStateRepository = curesStateRepository

        if let loaded = self.curesStateRepository.load() {
            curesDiscovered = [
                .blue: loaded.blue,
                .yellow: loaded.yellow,
                .black: loaded.black,
                .red: loaded.red
            ]
        }

        subscribeToCuresStateChanges()
    }
}
