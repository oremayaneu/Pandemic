import Combine
import Foundation
import SwiftUI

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
        mapRepository.getAllCities()
    }

    var edges: [CityEdge] {
        mapRepository.getAllEdges()
    }

    // MARK: - Publisher

    private func subscribeToCityStateChanges() {
        cityStateRepository.statePublisher
            .compactMap { $0 }
            .assign(to: &$cityStates)
    }

    private func subscribeToPlayerChanges() {
        playerRepository.statePublisher
            .compactMap { $0 }
            .assign(to: &$players)
    }

    private func subscribeToPlayerStateChanges() {
        playerStateRepository.statePublisher
            .compactMap { $0 }
            .assign(to: &$playerStates)
    }

    // MARK: - Dependency

    private let mapRepository: MapRepository
    private let cityStateRepository: CityStateRepository
    private let playerRepository: PlayerRepository
    private let playerStateRepository: PlayerStateRepository

    // MARK: - Initialization

    init(
        mapRepository: MapRepository = MapRepository(),
        cityStateRepository: CityStateRepository = CityStateRepository(),
        playerRepository: PlayerRepository = PlayerRepository(),
        playerStateRepository: PlayerStateRepository = PlayerStateRepository()
    ) {
        self.mapRepository = mapRepository
        self.cityStateRepository = cityStateRepository
        self.playerRepository = playerRepository
        self.playerStateRepository = playerStateRepository

        loadCityStates()
        loadPlayers()
        loadPlayerStates()

        subscribeToCityStateChanges()
        subscribeToPlayerChanges()
        subscribeToPlayerStateChanges()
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

    private func loadCityStates() {
        if let loaded = cityStateRepository.load() {
            cityStates = loaded
        } else {
            cityStates = Dictionary(
                uniqueKeysWithValues: mapRepository.getAllCities().map { city in
                    (city.id, CityState(cityId: city.id))
                }
            )
        }
    }

    private func loadPlayers() {
        players = playerRepository.load() ?? []
    }

    private func loadPlayerStates() {
        playerStates = playerStateRepository.load() ?? [:]
    }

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
