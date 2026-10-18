import Combine
import Foundation
import SwiftUI

class PlayerCardBoxViewModel: ObservableObject {
    @Published var playerID: String
    @Published var role: String
    @Published var location: String
    @Published var color: Color
    @Published var isCurrentPlayer: Bool
    @Published var handCardCount: Int = 4

    init(playerID: String, role: String, location: String, color: Color, isCurrentPlayer: Bool) {
        self.playerID = playerID
        self.role = role
        self.location = location
        self.color = color
        self.isCurrentPlayer = isCurrentPlayer
    }
}
