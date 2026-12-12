struct CurrentTurn: Codable {
    var currentPlayerId: String
    var phase: Phase
    var actionCount: Int
    /// 作戦エキスパート特殊移動をこのターンに使用済みか
    var isExecutedOperationsExpertMove: Bool
    /// 静かな夜が発動中か
    var isActiveOneQuietNight: Bool

    init(
        currentPlayerId: String = "",
        phase: Phase = .action,
        actionCount: Int = 1,
        isExecutedOperationsExpertMove: Bool = false,
        isActiveOneQuietNight: Bool = false
    ) {
        self.currentPlayerId = currentPlayerId
        self.phase = phase
        self.actionCount = phase == .action ? actionCount : 0
        self.isExecutedOperationsExpertMove = isExecutedOperationsExpertMove
        self.isActiveOneQuietNight = isActiveOneQuietNight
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

        // ターン交代で1ターン系フラグをリセットする。それ以外の遷移では引き継ぐ。
        // 静かな夜の消費漏れが次のプレイヤーに波及しないための安全策でもある
        let isTurnChange = self.phase == .infection
        return CurrentTurn(
            currentPlayerId: id,
            phase: phase,
            actionCount: count,
            isExecutedOperationsExpertMove: isTurnChange ? false : isExecutedOperationsExpertMove,
            isActiveOneQuietNight: isTurnChange ? false : isActiveOneQuietNight
        )
    }
}

enum Phase: String, Codable {
    case action
    case cardDraw
    case infection
}
