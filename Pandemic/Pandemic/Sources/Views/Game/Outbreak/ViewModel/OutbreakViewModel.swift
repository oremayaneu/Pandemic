import Combine
import Foundation

class OutbreakViewModel: ObservableObject {
    // MARK: - State

    @Published var outbreakCount: Int = 0

    // MARK: - Publisher

    private func subscribeToOutbreakStateChanges() {
        outbreakStateRepository.statePublisher
            .compactMap { $0?.outbreakCount }
            .removeDuplicates()
            .sink { [weak self] count in
                guard let self else { return }
                updateCount(count)
            }
            .store(in: &cancellables)
    }

    // MARK: - Dependency

    private let outbreakStateRepository: OutbreakStateRepository
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    init(outbreakStateRepository: OutbreakStateRepository = .shared) {
        self.outbreakStateRepository = outbreakStateRepository

        if let loaded = self.outbreakStateRepository.load() {
            outbreakCount = loaded.outbreakCount
        }

        subscribeToOutbreakStateChanges()
    }

    // MARK: - Private

    func updateCount(_ count: Int) {
        outbreakCount = count

        if count == 8 {
            // 敗北
            NotificationCenter.default.post(
                name: Notification.Name("GameSet"),
                object: self,
                userInfo: ["status": GameStatus.lost, "reason": "アウトブレイクの回数が8回に到達した"]
            )
        }
    }
}
