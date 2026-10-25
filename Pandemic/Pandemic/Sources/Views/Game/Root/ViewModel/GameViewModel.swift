import Combine
import Foundation
import SwiftUI

final class GameViewModel: ObservableObject {
    // MARK: - State

    @Published var showExitConfirmation: Bool = false

    // MARK: - Initialization

    init() {
    }
}
