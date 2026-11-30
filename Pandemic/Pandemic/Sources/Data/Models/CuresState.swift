struct CuresState: Codable {
    var blue: CureStatus
    var yellow: CureStatus
    var black: CureStatus
    var red: CureStatus

    init(
        blue: CureStatus = .notDiscovered,
        yellow: CureStatus = .notDiscovered,
        black: CureStatus = .notDiscovered,
        red: CureStatus = .notDiscovered
    ) {
        self.blue = blue
        self.yellow = yellow
        self.black = black
        self.red = red
    }

    func getStatus(_ color: VirusColor) -> CureStatus {
        switch color {
        case .blue: blue
        case .yellow: yellow
        case .black: black
        case .red: red
        }
    }

    func getCureDiscoveredColors() -> [VirusColor] {
        VirusColor.allCases.filter {
            getStatus($0) != .notDiscovered
        }
    }

    mutating func discoverCure(of color: VirusColor) {
        switch color {
        case .blue:
            blue = .discovered
        case .yellow:
            yellow = .discovered
        case .red:
            red = .discovered
        case .black:
            black = .discovered
        }
    }

    mutating func eradicateCure(of color: VirusColor) {
        switch color {
        case .blue:
            blue = .eradicated
        case .yellow:
            yellow = .eradicated
        case .red:
            red = .eradicated
        case .black:
            black = .eradicated
        }
    }

    var isAllDiscovered: Bool {
        blue != .notDiscovered &&
        yellow != .notDiscovered &&
        red != .notDiscovered &&
        black != .notDiscovered
    }
}
