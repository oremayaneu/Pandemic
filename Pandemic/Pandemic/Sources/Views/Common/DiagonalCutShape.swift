import SwiftUI

struct DiagonalCutShape: Shape {
    let angle: CGFloat
    let cutHeight: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let angleInRadians = angle * .pi / 180
        let cutWidth = cutHeight / tan(angleInRadians)

        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX - cutWidth, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: cutHeight))
        path.addLine(to: CGPoint(x: 0, y: cutHeight))
        path.closeSubpath()

        return path
    }
}
