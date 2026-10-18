import Combine
import Foundation
import SwiftUI

@MainActor
final class MapViewModel: ObservableObject {
    @Published var scale: CGFloat = 1.0
    @Published var lastScale: CGFloat = 1.0
    @Published var offset: CGSize = .zero
    @Published var lastOffset: CGSize = .zero

    let minScale: CGFloat = 1.0
    let maxScale: CGFloat = 5.0

    private let mapData = MapDataLoader.loadMapData()

    var cities: [City] {
        mapData.cities
    }

    var edges: [CityEdge] {
        mapData.edges
    }

    // MARK: - Magnification

    func updateMagnification(
        _ value: MagnifyGesture.Value,
        containerSize: CGSize,
        mapSize: CGSize
    ) {
        let newScale = min(
            max(
                lastScale * value.magnification,
                minScale
            ),
            maxScale
        )

        // コンテナ中央を原点としたピンチ開始位置
        let anchor = CGPoint(
            x: (value.startAnchor.x - 0.5)
                * containerSize.width,
            y: (value.startAnchor.y - 0.5)
                * containerSize.height
        )

        let ratio = newScale / lastScale

        let newOffset = CGSize(
            width: anchor.x
                + (lastOffset.width - anchor.x) * ratio,
            height: anchor.y
                + (lastOffset.height - anchor.y) * ratio
        )

        scale = newScale

        offset = clampedOffset(
            newOffset,
            scale: newScale,
            containerSize: containerSize,
            mapSize: mapSize
        )
    }

    func endMagnification() {
        lastScale = scale

        if scale <= minScale {
            resetPosition()
        } else {
            lastOffset = offset
        }
    }

    // MARK: - Drag

    func updateDrag(
        _ translation: CGSize,
        containerSize: CGSize,
        mapSize: CGSize
    ) {
        let newOffset = CGSize(
            width: lastOffset.width + translation.width,
            height: lastOffset.height + translation.height
        )

        offset = clampedOffset(
            newOffset,
            scale: scale,
            containerSize: containerSize,
            mapSize: mapSize
        )
    }

    func endDrag() {
        lastOffset = offset
    }

    // MARK: - Layout

    func updateOnSizeChange(
        containerSize: CGSize,
        mapSize: CGSize
    ) {
        offset = clampedOffset(
            offset,
            scale: scale,
            containerSize: containerSize,
            mapSize: mapSize
        )

        lastOffset = offset
    }

    // MARK: - Offset Clamping

    private func clampedOffset(
        _ proposed: CGSize,
        scale: CGFloat,
        containerSize: CGSize,
        mapSize: CGSize
    ) -> CGSize {
        let scaledWidth = mapSize.width * scale
        let scaledHeight = mapSize.height * scale

        let maxX = max(
            0,
            (scaledWidth - containerSize.width) / 2
        )

        let maxY = max(
            0,
            (scaledHeight - containerSize.height) / 2
        )

        return CGSize(
            width: min(max(proposed.width, -maxX), maxX),
            height: min(max(proposed.height, -maxY), maxY)
        )
    }

    // MARK: - Reset

    private func resetPosition() {
        scale = minScale
        lastScale = minScale
        offset = .zero
        lastOffset = .zero
    }
}
