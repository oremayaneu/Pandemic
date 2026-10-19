import Combine
import Foundation

enum CureStatus: Codable {
    case notFound       // 未発見
    case found          // 発見済み
    case eradicated     // 根絶
}

class CuresFoundViewModel: ObservableObject {
    @Published var curesFound: [VirusColor: CureStatus] = Dictionary(
        uniqueKeysWithValues: VirusColor.allCases.map { ($0, .notFound) }
    )
}
