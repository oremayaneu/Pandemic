import SwiftUI

struct EdgeLayerView: View {
    let cities: [City]
    let edges: [CityEdge]
    let converter: MapCoordinateConverter

    /// エッジの色
    private let color: Color = .white.opacity(0.3)

    /// 地図の左右端をまたぐ接続
    private let wrapAroundEdges: Set<String> = [
        "san_francisco|tokyo",
        "manila|san_francisco",
        "los_angeles|sydney"
    ]

    /// 始点・終点の順序に依存しない識別キー
    private static func edgeKey(
        _ cityA: String,
        _ cityB: String
    ) -> String {
        [cityA, cityB]
            .sorted()
            .joined(separator: "|")
    }

    var body: some View {
        Canvas { context, _ in
            let mapRect = converter.transformedMapRect

            // 背景地図の表示範囲外には線を描画しない
            context.clip(to: Path(mapRect))

            let cityByID = Dictionary(
                uniqueKeysWithValues: cities.map {
                    ($0.id, $0)
                }
            )

            var drawnEdges = Set<String>()

            for edge in edges {
                let key = Self.edgeKey(
                    edge.fromCityID,
                    edge.toCityID
                )

                // 双方向の重複エッジを1回だけ描画
                guard drawnEdges.insert(key).inserted else {
                    continue
                }

                guard
                    let from = cityByID[edge.fromCityID],
                    let to = cityByID[edge.toCityID]
                else {
                    continue
                }

                let start = converter.screenPosition(
                    x: from.x,
                    y: from.y
                )

                let end = converter.screenPosition(
                    x: to.x,
                    y: to.y
                )

                if wrapAroundEdges.contains(key) {
                    drawWrappedEdge(
                        from: start,
                        to: end,
                        mapWidth: mapRect.width,
                        context: context
                    )
                } else {
                    var path = Path()
                    path.move(to: start)
                    path.addLine(to: end)

                    context.stroke(
                        path,
                        with: .color(color),
                        lineWidth: 2
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }

    /// 地図の左右端をまたぐエッジを描画する
    private func drawWrappedEdge(
        from start: CGPoint,
        to end: CGPoint,
        mapWidth: CGFloat,
        context: GraphicsContext
    ) {
        guard mapWidth > 0 else {
            return
        }

        var adjustedEnd = end
        let deltaX = end.x - start.x

        // 拡大縮小後の地図幅を基準に短い経路を選択
        if deltaX > mapWidth / 2 {
            adjustedEnd.x -= mapWidth
        } else if deltaX < -mapWidth / 2 {
            adjustedEnd.x += mapWidth
        }

        // 左右に地図幅分ずらした線を描画する。
        // 描画範囲は transformedMapRect でクリップされる。
        for offset in [-mapWidth, 0, mapWidth] {
            var path = Path()

            path.move(
                to: CGPoint(
                    x: start.x + offset,
                    y: start.y
                )
            )

            path.addLine(
                to: CGPoint(
                    x: adjustedEnd.x + offset,
                    y: adjustedEnd.y
                )
            )

            context.stroke(
                path,
                with: .color(color),
                lineWidth: 2
            )
        }
    }
}
