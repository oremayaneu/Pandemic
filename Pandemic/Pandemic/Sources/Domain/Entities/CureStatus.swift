import Foundation

enum CureStatus: String, Codable {
    case notDiscovered = "not_discovered"
    case discovered = "discovered"
    case eradicated = "eradicated"
}
