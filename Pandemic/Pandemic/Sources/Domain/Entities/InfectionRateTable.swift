import Foundation

struct InfectionRateTable {
    static let ratesPerPosition: [Int] = [2, 2, 2, 3, 3, 4, 4]

    static func rate(at position: Int) -> Int {
        guard position >= 1, position <= 7 else { return 0 }
        return ratesPerPosition[position - 1]
    }
}
