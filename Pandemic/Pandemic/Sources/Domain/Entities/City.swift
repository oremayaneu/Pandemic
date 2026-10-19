import SwiftUI

struct City: Identifiable, Codable {
    let id: String
    let nameJa: String
    let color: DiseaseColor

    /// 地図画像に対する相対座標（0.0〜1.0）
    let x: CGFloat
    let y: CGFloat

    var name: String {
        nameJa
    }
}
