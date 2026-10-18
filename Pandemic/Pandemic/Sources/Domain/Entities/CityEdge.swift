import SwiftUI

struct CityEdge: Identifiable, Codable {
    let id: String
    let fromCityID: String
    let toCityID: String
}
