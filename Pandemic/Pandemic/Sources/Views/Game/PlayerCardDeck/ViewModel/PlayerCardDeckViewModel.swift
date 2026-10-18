import Combine
import Foundation

class PlayerCardDeckViewModel: ObservableObject {
    @Published var deckCount: Int = 0
    @Published var discardPileCount: Int = 0
}
