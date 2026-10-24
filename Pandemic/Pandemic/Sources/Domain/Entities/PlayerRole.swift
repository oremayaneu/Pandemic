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
            return "衛生兵"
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

    var abilityText: String {
        switch self {
        case .scientist:
            return "・同一の色のカード4枚で、治療薬を発見する。"
        case .researcher:
            return "・1アクションを消費して、自分の手札の都市カード1枚を、同じ都市にいる他のプレイヤーへ渡す。自分がいる都市以外のカードを渡すことができる。"
        case .medic:
            return "・感染者の治療時に、その都市にある病原体コマのうち1色すべてを取り除く。\n・自分がいる都市にある、すでに治療薬が発見されている病原体コマ全てを自動的に取り除く(さらに、その都市に治療薬が発見されている病原体コマが置かれることを防ぐ)。"
        case .dispatcher:
            return "・自分のターンに、他のプレイヤーのコマを、自分のコマと同じ要領で移動する。\n・1アクションを消費して、いずれかのプレイヤーのコマ1つを、プレイヤーコマがある他の都市へ移動する。\n\n他のプレイヤーのコマを移動する前に、そのプレイヤーの許可を得ること。"
        case .operationsExpert:
            return "・1アクションを消費して、都市カードを使わずに、自分がいる都市に調査基地1つを設置する。\n・各ターンに1度、1アクションを消費して、いずれかの都市カード1枚を捨て札にすることで、調査基地のある都市から好きな都市へ移動する。"
        case .quarantineSpecialist:
            return "・自分がいる都市と、その都市に隣接するすべての都市に病原体コマが置かれること(とアウトブレイク)を防ぐ。"
        case .contingencyPlanner:
            return "・1アクションを消費して、捨て札にあるイベントカード1枚を取って、このカードの上に置き、再度使用可能となる。\n・このカードの上に置いたイベントカードは、使用したらゲームから取り除く。\n\nこのカードの上にはイベントカードは1枚しか置くことができず、そのイベントカードはあなたの手札の枚数には含まれない。"
        }
    }
}
