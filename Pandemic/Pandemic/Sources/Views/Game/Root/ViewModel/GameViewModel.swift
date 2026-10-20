import Combine
import Foundation
import SwiftUI

class GameViewModel: ObservableObject {
    @Published var selectedCity: String?
    @Published var showPlayerInfo: Bool = false
    @Published var showExitConfirmation: Bool = false
}
