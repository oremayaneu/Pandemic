import Combine
import Foundation
import SwiftUI

class PlayerCardsAreaViewModel: ObservableObject {
    @Published var players: [PlayerData] = [
        PlayerData(id: "P1", role: "科学者", location: "アトランタ", color: "blue", isCurrentPlayer: true),
        PlayerData(id: "P2", role: "衛生管理者", location: "シカゴ", color: "yellow", isCurrentPlayer: false),
        PlayerData(id: "P3", role: "検疫官", location: "ロンドン", color: "black", isCurrentPlayer: false),
        PlayerData(id: "P4", role: "通信司令員", location: "東京", color: "red", isCurrentPlayer: false)
    ]
}

struct PlayerData: Identifiable {
    let id: String
    let role: String
    let location: String
    let color: String
    let isCurrentPlayer: Bool
}
