struct CuresState: Codable {
    var blue: CureStatus
    var yellow: CureStatus
    var black: CureStatus
    var red: CureStatus

    init(
        blue: CureStatus = .notFound,
        yellow: CureStatus = .notFound,
        black: CureStatus = .notFound,
        red: CureStatus = .notFound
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

    func getCureFoundColors() -> [VirusColor] {
        VirusColor.allCases.filter {
            getStatus($0) != .notFound
        }
    }
}
