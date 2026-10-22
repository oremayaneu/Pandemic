import Foundation

struct InfectionCardDeck: Codable {
    var drawPile: [String]
    var discardPile: [String]

    init(
        drawPile: [String] = [],
        discardPile: [String] = []
    ) {
        self.drawPile = drawPile
        self.discardPile = discardPile
    }
}
