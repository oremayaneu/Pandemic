import Combine
import Foundation
import SwiftUI

class GameViewModel: ObservableObject {
    // MARK: - State

    @Published var showPlayerInfo: Bool = false
    @Published var showExitConfirmation: Bool = false

    // MARK: - Initialization

    init() {
    }
}
