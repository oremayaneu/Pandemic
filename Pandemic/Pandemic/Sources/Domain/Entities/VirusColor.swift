import SwiftUI

enum VirusColor: String, CaseIterable, Codable {
    case blue
    case yellow
    case black
    case red

    var swiftUIColor: Color {
        switch self {
        case .blue:
            return .blue
        case .yellow:
            return .yellow
        case .black:
            return .virusBlack
        case .red:
            return .red
        }
    }
}
