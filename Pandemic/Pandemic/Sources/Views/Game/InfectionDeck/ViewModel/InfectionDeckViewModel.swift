import Combine
import Foundation

class InfectionDeckViewModel: ObservableObject {
    @Published var deckCount: Int = 0
    @Published var discardPileCount: Int = 0
}
