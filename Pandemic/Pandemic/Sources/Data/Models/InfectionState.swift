struct InfectionState: Codable {
    var infectionRatePosition: Int

    init(infectionRatePosition: Int = 1) {
        self.infectionRatePosition = infectionRatePosition
    }

    mutating func increaseRate() {
        infectionRatePosition += 1
    }
}
