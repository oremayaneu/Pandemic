import SwiftUI

struct MapCoordinateConverter {
    let mapRect: CGRect
    let containerSize: CGSize
    let scale: CGFloat
    let offset: CGSize

    /// 拡大縮小・移動後の地図画像の表示矩形
    var transformedMapRect: CGRect {
        let center = CGPoint(
            x: containerSize.width / 2,
            y: containerSize.height / 2
        )

        return CGRect(
            x: center.x
                + (mapRect.minX - center.x) * scale
                + offset.width,
            y: center.y
                + (mapRect.minY - center.y) * scale
                + offset.height,
            width: mapRect.width * scale,
            height: mapRect.height * scale
        )
    }

    /// 地図画像上の相対座標を画面座標に変換する
    func screenPosition(
        x: CGFloat,
        y: CGFloat
    ) -> CGPoint {
        let mapPoint = CGPoint(
            x: mapRect.minX + x * mapRect.width,
            y: mapRect.minY + y * mapRect.height
        )

        let center = CGPoint(
            x: containerSize.width / 2,
            y: containerSize.height / 2
        )

        return CGPoint(
            x: center.x
                + (mapPoint.x - center.x) * scale
                + offset.width,
            y: center.y
                + (mapPoint.y - center.y) * scale
                + offset.height
        )
    }
}
