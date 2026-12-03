struct CurrentTurn: Codable {
    var currentPlayerId: String
    var phase: Phase
    var actionCount: Int
    // TODO: 静かな夜ステータスの保持

    init(
        currentPlayerId: String = "",
        phase: Phase = .action,
        actionCount: Int = 1
    ) {
        self.currentPlayerId = currentPlayerId
        self.phase = phase
        self.actionCount = phase == .action ? actionCount : 0
    }

    func nextPhase(nextPlayerID: String?) -> Self? {
        var id = self.currentPlayerId
        var phase = self.phase
        var count = self.actionCount

        switch self.phase {
        case .action:
            if self.actionCount < 4 {
                count += 1
            } else {
                phase = .cardDraw
                count = 0
            }
        case .cardDraw:
            phase = .infection
        case .infection:
            guard let nextPlayerID else { return nil }
            id = nextPlayerID
            phase = .action
            count = 1
        }

        return CurrentTurn(currentPlayerId: id, phase: phase, actionCount: count)
    }
}

enum Phase: String, Codable {
    case action
    case cardDraw
    case infection
}
