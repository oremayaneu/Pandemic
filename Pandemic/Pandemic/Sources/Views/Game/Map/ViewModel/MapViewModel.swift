import Combine
import Foundation
import SwiftUI

class MapViewModel: ObservableObject {
    @Published var scale: CGFloat = 1.0
    @Published var lastScale: CGFloat = 1.0
    @Published var offset: CGSize = .zero
    @Published var lastOffset: CGSize = .zero

    let minScale: CGFloat = 1.0
    let maxScale: CGFloat = 5.0

    func updateMagnification(_ value: MagnifyGesture.Value, containerSize: CGSize) {
        let newScale = min(
            max(lastScale * value.magnification, minScale),
            maxScale
        )

        let anchor = CGPoint(
            x: (value.startAnchor.x - 0.5) * containerSize.width,
            y: (value.startAnchor.y - 0.5) * containerSize.height
        )

        let ratio = newScale / lastScale

        let newOffset = CGSize(
            width: anchor.x + (lastOffset.width - anchor.x) * ratio,
            height: anchor.y + (lastOffset.height - anchor.y) * ratio
        )

        scale = newScale
        offset = clampedOffset(newOffset, scale: newScale, containerSize: containerSize)
    }

    func endMagnification() {
        lastScale = scale

        if scale <= minScale {
            resetPosition()
        } else {
            lastOffset = offset
        }
    }

    func updateDrag(_ translation: CGSize, containerSize: CGSize) {
        let newOffset = CGSize(
            width: lastOffset.width + translation.width,
            height: lastOffset.height + translation.height
        )

        offset = clampedOffset(newOffset, scale: scale, containerSize: containerSize)
    }

    func endDrag() {
        lastOffset = offset
    }

    func updateOnSizeChange(_ containerSize: CGSize) {
        offset = clampedOffset(offset, scale: scale, containerSize: containerSize)
        lastOffset = offset
    }

    private func clampedOffset(
        _ proposed: CGSize,
        scale: CGFloat,
        containerSize: CGSize
    ) -> CGSize {
        let scaledWidth = containerSize.width * scale
        let scaledHeight = containerSize.height * scale

        let maxX = max(0, (scaledWidth - containerSize.width) / 2)
        let maxY = max(0, (scaledHeight - containerSize.height) / 2)

        return CGSize(
            width: min(max(proposed.width, -maxX), maxX),
            height: min(max(proposed.height, -maxY), maxY)
        )
    }

    private func resetPosition() {
        scale = minScale
        lastScale = minScale
        offset = .zero
        lastOffset = .zero
    }
}
