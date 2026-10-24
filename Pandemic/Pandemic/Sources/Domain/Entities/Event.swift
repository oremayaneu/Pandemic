import SwiftUI

enum Event: String, Codable {
    case airlift
    case governmentGrant
    case forecast
    case resilientPopulation
    case oneQuietNight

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
            return "プレイヤーのコマ(自分のコマまたは他のプレイヤーのコマ)1つを、いずれかの都市へ移動する。\n他のプレイヤーのコマを移動する際は、そのプレイヤーの許可を得ること。"
        case .governmentGrant:
            return "調査基地1つを、いずれかの都市に、都市カードを使わずに配置する。"
        case .forecast:
            return "感染カードの山札の上から6枚のカードを見る。\nそれらを好きな順番で感染カードの山札の上に戻す。"
        case .resilientPopulation:
            return "感染カードの捨て札からカード1枚を取り、そのカードをゲームから取り除く。このカードは、エピデミック時の「感染」と「度合いの増加」ステップの間に使用することができる。"
        case .oneQuietNight:
            return "次の「感染の処理」フェイズを実行しない(感染カードを引かなくてよい)。"
        }
    }
}
