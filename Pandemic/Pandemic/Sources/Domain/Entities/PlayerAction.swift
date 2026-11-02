enum PlayerAction: String {
    case driveFerry = "駆けつける"
    case directFlight = "直行便"
    case charterFlight = "チャーター便"
    case shuttleFlight = "シャトル便"
    case buildResearchStation = "調査基地の設置"
    case treatDisease = "感染者の治療"
    case shareKnowledge = "知識の共有"
    case discoverCure = "治療薬の発見"

    var description: String {
        return switch self {
        case .driveFerry:
            "現在地に隣接する都市へ移動する"
        case .directFlight:
            "手札の目的地の都市カードを捨て、その都市へ移動する"
        case .charterFlight:
            "手札の現在地の都市カードを捨て、任意の都市へ移動する"
        case .shuttleFlight:
            "現在地に調査基地がある場合、別の調査基地がある都市へ移動する"
        case .buildResearchStation:
            "現在地の都市カードを捨て、現在地に調査基地を設置する。調査基地がすでに6個すべて設置されている場合は、盤上の任意の調査基地を取り除き、現在地に置き直す"
        case .treatDisease:
            "現在地にある疾患キューブを1個取り除く。治療薬発見済みの色を治療する場合、その都市にある同色キューブをすべて取り除く"
        case .shareKnowledge:
            "自分と相手が同じ都市にいること。現在地と一致する都市カードを1枚、相手に渡すか相手から受け取る"
        case .discoverCure:
            "調査基地のある都市で、同色の都市カードを通常5枚捨ててその色の治療薬を発見する。科学者は4枚でよい"
        }
    }
}
