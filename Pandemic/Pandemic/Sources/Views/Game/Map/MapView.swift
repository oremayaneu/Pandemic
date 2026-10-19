import SwiftUI

struct MapView: View {
    @ObservedObject var viewModel = MapViewModel()

    private var mapAspectRatio: CGFloat { 1474 / 1067 }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size

            // scaledToFit と同じサイズ計算
            let aspectRatio = mapAspectRatio

            let mapWidth = min(
                size.width,
                size.height * aspectRatio
            )

            let mapHeight = mapWidth / aspectRatio

            let mapRect = CGRect(
                x: (size.width - mapWidth) / 2,
                y: (size.height - mapHeight) / 2,
                width: mapWidth,
                height: mapHeight
            )

            let converter = MapCoordinateConverter(
                mapRect: mapRect,
                containerSize: size,
                scale: viewModel.scale,
                offset: viewModel.offset
            )

            ZStack {
                // 地図画像
                Image(.worldMap)
                    .resizable()
                    .frame(
                        width: mapWidth,
                        height: mapHeight
                    )
                    .scaleEffect(viewModel.scale)
                    .offset(viewModel.offset)

                // 都市間のエッジ
                EdgeLayer(
                    cities: viewModel.cities,
                    edges: viewModel.edges,
                    converter: converter
                )

                // 都市ノード
                ForEach(viewModel.cities) { city in
                    CityNodeView(
                        city: city,
                        color: colorForCity(city.color)
                    )
                    .position(
                        converter.screenPosition(
                            x: city.x,
                            y: city.y
                        )
                    )
                }
            }
            .frame(
                width: size.width,
                height: size.height
            )
            .contentShape(Rectangle())
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        viewModel.updateMagnification(
                            value,
                            containerSize: size,
                            mapSize: CGSize(
                                width: mapWidth,
                                height: mapHeight
                            )
                        )
                    }
                    .onEnded { _ in
                        viewModel.endMagnification()
                    }
            )
            .simultaneousGesture(
                DragGesture()
                    .onChanged { value in
                        viewModel.updateDrag(
                            value.translation,
                            containerSize: size,
                            mapSize: CGSize(
                                width: mapWidth,
                                height: mapHeight
                            )
                        )
                    }
                    .onEnded { _ in
                        viewModel.endDrag()
                    }
            )
            .onChange(of: geometry.size) { _, _ in
                viewModel.updateOnSizeChange(
                    containerSize: size,
                    mapSize: CGSize(
                        width: mapWidth,
                        height: mapHeight
                    )
                )
            }
        }
        .background(Color.gameBoardBackground)
        .ignoresSafeArea()
    }

    private func colorForCity(_ color: String) -> Color {
        switch color {
        case "blue":
            return .blue
        case "yellow":
            return .yellow
        case "black":
            return .black
        case "red":
            return .red
        default:
            return .gray
        }
    }
}

#Preview {
    MapView()
}
