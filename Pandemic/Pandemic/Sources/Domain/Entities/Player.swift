import Foundation

struct Player: Identifiable, Codable {
    let id: String
    let role: PlayerRole

    var name: String { id }
}
