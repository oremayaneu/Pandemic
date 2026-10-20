import Combine
import Foundation
import SwiftUI

@MainActor
final class MapViewModel: ObservableObject {
    // MARK: - State

    @Published var scale: CGFloat = 1.0
    @Published var lastScale: CGFloat = 1.0
    @Published var offset: CGSize = .zero
    @Published var lastOffset: CGSize = .zero
    @Published var cityStates: [String: CityState] = [:]
    @Published var players: [Player] = []
    @Published var playerStates: [String: PlayerState] = [:]

    // MARK: - Property

    let minScale: CGFloat = 1.0
    let maxScale: CGFloat = 5.0

    var cities: [City] {
        mapData.cities
    }

    var edges: [CityEdge] {
        mapData.edges
    }

    // MARK: - Dependency

    private let mapData = MapDataLoader.loadMapData()

    // MARK: - Initialization

    init() {
        cityStates = Dictionary(
            uniqueKeysWithValues: mapData.cities.map { city in
                (city.id, CityState(cityId: city.id))
            }
        )
    }

    // MARK: - Action

    /// 指定された都市にいるプレイヤーを取得する
    func playersInCity(_ cityId: String) -> [Player] {
        players.filter { player in
            guard let playerState = playerStates[player.id] else {
                return false
            }
            return playerState.currentCityId == cityId
        }
    }

    /// ピンチズームジェスチャーの値を処理してスケールとオフセットを更新する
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

        /// コンテナ中央を原点としたピンチ開始位置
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

    /// ピンチズームジェスチャーの終了時に、スケールとオフセットの前フレーム値を更新する
    func endMagnification() {
        lastScale = scale

        if scale <= minScale {
            resetPosition()
        } else {
            lastOffset = offset
        }
    }

    /// ドラッグジェスチャーの値を処理してオフセットを更新する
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

    /// ドラッグジェスチャーの終了時に、オフセットの前フレーム値を更新する
    func endDrag() {
        lastOffset = offset
    }

    /// コンテナサイズ変更時にオフセットを再計算してレイアウトを調整する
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

    // MARK: - Private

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

    private func resetPosition() {
        scale = minScale
        lastScale = minScale
        offset = .zero
        lastOffset = .zero
    }
}
