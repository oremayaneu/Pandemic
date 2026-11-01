import Combine
import Foundation

class OutbreakViewModel: ObservableObject {
    // MARK: - State

    @Published var outbreakCount: Int = 0

    // MARK: - Publisher

    private func subscribeToOutbreakStateChanges() {
        outbreakStateRepository.statePublisher
            .compactMap { $0?.outbreakCount }
            .assign(to: &$outbreakCount)
    }

    // MARK: - Dependency

    private let outbreakStateRepository: OutbreakStateRepository

    // MARK: - Initialization

    init(outbreakStateRepository: OutbreakStateRepository = .shared) {
        self.outbreakStateRepository = outbreakStateRepository

        if let loaded = self.outbreakStateRepository.load() {
            outbreakCount = loaded.outbreakCount
        }

        subscribeToOutbreakStateChanges()
    }
}
