import Combine
import Foundation

class VirusCubeRemainingViewModel: ObservableObject {
    @Published var blueCubesRemaining: Int = 24
    @Published var yellowCubesRemaining: Int = 24
    @Published var blackCubesRemaining: Int = 24
    @Published var redCubesRemaining: Int = 24
}
