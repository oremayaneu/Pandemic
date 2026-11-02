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
            return .black
        case .red:
            return .red
        }
    }

    var cubeImage: ImageResource {
        switch self {
        case .blue:
            return .cubeBlue
        case .yellow:
            return .cubeYellow
        case .black:
            return .cubeBlack
        case .red:
            return .cubeRed
        }
    }
}
