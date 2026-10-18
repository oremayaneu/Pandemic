import Combine
import Foundation

class CuresFoundViewModel: ObservableObject {
    @Published var curesFound: [String: Bool] = [
        "blue": false,
        "yellow": false,
        "black": false,
        "red": false
    ]
}
