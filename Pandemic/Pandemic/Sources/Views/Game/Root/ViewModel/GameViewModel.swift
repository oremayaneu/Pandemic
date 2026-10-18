import Combine
import Foundation
import SwiftUI

class GameViewModel: ObservableObject {
    @Published var selectedCity: String?
    @Published var showPlayerInfo: Bool = false
    @Published var showExitConfirmation: Bool = false
    @Published var currentPlayerID: String = "Player1"
    @Published var currentPlayerRole: String = "科学者"
}
