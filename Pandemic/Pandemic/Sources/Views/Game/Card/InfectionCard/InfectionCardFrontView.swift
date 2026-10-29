import SwiftUI

struct InfectionCardFrontView: View {
    @StateObject private var viewModel = InfectionCardFrontViewModel()

    let cityId: String

    var city: City? {
        viewModel.getCity(from: cityId)
    }

    let headerHeight: CGFloat = 20
    var virusIcon: ImageResource? {
        guard let city else { return nil }
        switch city.color {
        case .yellow: return .virusYellow
        case .red: return .virusRed
        case .blue: return .virusBlue
        case .black: return .virusBlack
        }
    }

    var body: some View {
        if let city {
            ZStack(alignment: .center) {
                // Body: 周辺マップ
                Canvas { context, size in
                    let mapWidth = 1474.0 * 2 / 3
                    let mapHeight = 1067.0 * 2 / 3

                    // city座標（相対 0.0～1.0）を絶対座標に変換
                    let cityAbsX = city.x * mapWidth
                    let cityAbsY = city.y * mapHeight

                    // キャンバス中心に city を配置するためのオフセット
                    let offsetX = size.width / 2 - cityAbsX
                    let offsetY = size.height / 2 - cityAbsY

                    // 地図画像を描画
                    context.draw(
                        Image(.worldMap),
                        in: CGRect(
                            x: offsetX,
                            y: offsetY,
                            width: mapWidth,
                            height: mapHeight
                        )
                    )
                }
                .clipped()
                .overlay {
                    // 地図の明度を調整するレイヤー
                    Rectangle()
                        .fill(.black.opacity(0.4))
                }

                // Body: 都市マーカー
                LaserPointerMarkerView()

                // Header: ウイルスアイコン + 都市名
                HStack(alignment: .top, spacing: 4) {
                    Circle()
                        .fill(.white)
                        .stroke(city.color.swiftUIColor, lineWidth: 2)
                        .frame(width: headerHeight, height: headerHeight)
                        .overlay {
                            Image(virusIcon!)
                                .resizable()
                                .frame(width: headerHeight - 10, height: headerHeight - 10)
                        }

                    VStack(spacing: 0) {
                        Rectangle()
                            .fill(city.color.swiftUIColor)
                            .frame(height: headerHeight - 16)
                        Rectangle()
                            .fill(.white)
                            .frame(height: 16)
                            .overlay(alignment: .leading) {
                                Text(city.name)
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.black)
                                    .padding(2)
                            }
                        Spacer()
                    }
                    .clipShape(DiagonalCutShape(angle: 70, cutHeight: headerHeight))
                    .padding(.trailing, 3)
                }
                .padding(4)
            }
            .frame(width: 150, height: 100)
            .overlay(alignment: .bottomTrailing) {
                Image(virusIcon!)
                    .resizable()
                    .frame(width: 30, height: 30)
                    .padding(10)
            }
            .overlay {
                Rectangle()
                    .stroke(.gray, lineWidth: 1)
            }
        }
    }
}

#Preview {
    InfectionCardFrontView(cityId: "atlanta")
}
