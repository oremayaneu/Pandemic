struct OutbreakState: Codable {
    var outbreakCount: Int

    init(outbreakCount: Int = 0) {
        self.outbreakCount = outbreakCount
    }

    mutating func increaseCount() {
        outbreakCount += 1
    }
}
