import Foundation

struct InfectionRateTable {
    static let ratesPerPosition: [Int] = [2, 2, 2, 3, 3, 4, 4]

    /// 感染率マーカーの最終位置
    static var maxPosition: Int { ratesPerPosition.count }

    static func rate(at position: Int) -> Int {
        guard position >= 1, position <= maxPosition else { return 0 }
        return ratesPerPosition[position - 1]
    }
}
