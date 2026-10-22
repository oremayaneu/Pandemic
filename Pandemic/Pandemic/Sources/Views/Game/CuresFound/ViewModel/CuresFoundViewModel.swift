import Combine
import Foundation

class CuresFoundViewModel: ObservableObject {
    // MARK: - State

    @Published var curesFound: [VirusColor: CureStatus] = Dictionary(
        uniqueKeysWithValues: VirusColor.allCases.map { ($0, .notFound) }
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
            .assign(to: &$curesFound)
    }

    // MARK: - Dependency

    private let curesStateRepository: CuresStateRepository

    // MARK: - Initialization

    init(curesStateRepository: CuresStateRepository? = nil) {
        self.curesStateRepository = curesStateRepository ?? CuresStateRepository()

        if let loaded = self.curesStateRepository.load() {
            curesFound = [
                .blue: loaded.blue,
                .yellow: loaded.yellow,
                .black: loaded.black,
                .red: loaded.red
            ]
        }

        subscribeToCuresStateChanges()
    }
}
