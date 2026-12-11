struct InfectionState: Codable {
    var infectionRatePosition: Int

    init(infectionRatePosition: Int = 1) {
        self.infectionRatePosition = infectionRatePosition
    }

    mutating func increaseRate() {
        // 最終位置を超えて進めない
        infectionRatePosition = min(infectionRatePosition + 1, InfectionRateTable.maxPosition)
    }
}
