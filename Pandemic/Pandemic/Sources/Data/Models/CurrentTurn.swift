import Foundation

struct CurrentTurn: Codable {
    var currentPlayerId: String
    var phase: Phase
    var actionCount: Int

    init(
        currentPlayerId: String = "",
        phase: Phase = .action,
        actionCount: Int = 1
    ) {
        self.currentPlayerId = currentPlayerId
        self.phase = phase
        self.actionCount = phase == .action ? actionCount : 0
    }
}

enum Phase: String, Codable {
    case action
    case cardDraw
    case infection
}
