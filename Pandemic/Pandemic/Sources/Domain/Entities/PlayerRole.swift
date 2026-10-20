import SwiftUI

enum PlayerRole: String, CaseIterable, Codable {
    case scientist
    case researcher
    case medic
    case dispatcher
    case operationsExpert
    case quarantineSpecialist
    case contingencyPlanner

    var displayName: String {
        switch self {
        case .scientist:
            return "科学者"
        case .researcher:
            return "研究員"
        case .medic:
            return "衛生管理者"
        case .dispatcher:
            return "通信司令員"
        case .operationsExpert:
            return "作戦エキスパート"
        case .quarantineSpecialist:
            return "検疫官"
        case .contingencyPlanner:
            return "危機管理官"
        }
    }

    var color: Color {
        switch self {
        case .scientist:
            return .white
        case .researcher:
            return Color(red: 0.6, green: 0.4, blue: 0.2)  // 茶色
        case .medic:
            return .orange
        case .dispatcher:
            return .purple
        case .operationsExpert:
            return Color(red: 0.5, green: 0.9, blue: 0.2)  // 黄緑
        case .quarantineSpecialist:
            return Color(red: 0.0, green: 0.5, blue: 0.2)  // 深緑
        case .contingencyPlanner:
            return .cyan  // 水色
        }
    }
}
