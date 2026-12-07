@MainActor
final class UserInputCoordinator {
    // MARK: - Enum

    enum UserInputRequest {
        case confirmResilientPopulation
        case confirmAnyEventWhileTwoEpidemics
    }

    enum UserInputResponse {
        case confirmed
    }

    // MARK: - Singleton
    
    static let shared = UserInputCoordinator()

    // MARK: - Property

    var onRequest: ((UserInputRequest) -> Void)?

    private var continuation: CheckedContinuation<UserInputResponse, Never>?

    // MARK: - Request
    /// Presentation層への要求
    func request(_ request: UserInputRequest) async -> UserInputResponse {
        return await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            onRequest?(request)
        }
    }

    // MARK: - Respond
    /// Presentation層からの返答
    func respond(_ response: UserInputResponse) {
        guard let continuation else { return }

        self.continuation = nil
        continuation.resume(returning: response)
    }
}
