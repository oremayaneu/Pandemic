import SwiftUI

enum Event: String, Codable {
    case airlift = "airlift"
    case governmentGrant = "government_grant"
    case forecast = "forecast"
    case resilientPopulation = "resilient_population"
    case oneQuietNight = "one_quiet_night"

    static func from(_ string: String) -> Event? {
        let string = string.replacingOccurrences(of: "event_", with: "")
        return Event(rawValue: string)
    }

    var title: String {
        switch self {
        case .airlift:
            return "空輸"
        case .governmentGrant:
            return "政府の援助"
        case .forecast:
            return "予測"
        case .resilientPopulation:
            return "人口回復"
        case .oneQuietNight:
            return "静かな夜"
        }
    }

    var description: String {
        switch self {
        case .airlift:
            return "任意のプレイヤーコマ1個を任意の都市へ移動する。"
        case .governmentGrant:
            return "任意の都市に調査基地を設置する。調査基地がすでに6個すべて配置されている場合は、盤上の任意の調査基地を取り除き、指定した都市に置き直す。"
        case .forecast:
            return "感染山札の上から6枚（残りが6枚未満なら残っている枚数）を見て、任意の順番に並べ替えて山札の上に戻す。"
        case .resilientPopulation:
            return "感染捨て札から感染カードを1枚選び、ゲームから除外する。その都市が以後感染しなくなるわけではない。このカードはエピデミックの「感染（Infect）」と「度合いの増加（Intensify）」の間にも使用できる。"
        case .oneQuietNight:
            return "次に行われる感染フェーズを1回スキップする。感染カードは引かない。"
        }
    }

    var imageResource: ImageResource {
        switch self {
        case .airlift:
            return .eventAirlift
        case .governmentGrant:
            return .eventGovernmentGrant
        case .forecast:
            return .eventForecast
        case .resilientPopulation:
            return .eventResilientPopulation
        case .oneQuietNight:
            return .eventOneQuietNight
        }
    }
}
