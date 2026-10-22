import Combine
import Foundation

class CuresFoundViewModel: ObservableObject {
    @Published var curesFound: [VirusColor: CureStatus] = Dictionary(
        uniqueKeysWithValues: VirusColor.allCases.map { ($0, .notFound) }
    )
}
