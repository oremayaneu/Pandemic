import SwiftUI

struct InfectionCardView: View {
    let city: City

    let headerHeight: CGFloat = 24
    var virusIcon: ImageResource {
        switch city.color {
        case .yellow: .virusYellow
        case .red: .virusRed
        case .blue: .virusBlue
        case .black: .virusBlack
        }
    }

    var body: some View {
        ZStack(alignment: .center) {
            // Body: 周辺マップ
            Canvas { context, size in
                let mapWidth = 1474.0
                let mapHeight = 1067.0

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
            Circle()
                .foregroundColor(city.color.swiftUIColor)
                .frame(width: 12, height: 12)

            // Header: ウイルスアイコン + 都市名
            HStack(alignment: .top, spacing: 4) {
                Circle()
                    .fill(.white)
                    .stroke(city.color.swiftUIColor, lineWidth: 2)
                    .frame(width: headerHeight, height: headerHeight)
                    .overlay {
                        Image(virusIcon)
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

            VStack {
                Spacer()
                // 右下ウイルスアイコン
                HStack {
                    Spacer()
                    Image(virusIcon)
                        .resizable()
                        .frame(width: 25, height: 25)
                }
                .padding(10)
            }
        }
        .overlay {
            Rectangle()
                .stroke(city.color.swiftUIColor.opacity(0.75), lineWidth: 2)
        }
        .frame(width: 150, height: 100)
    }
}

#Preview {
    InfectionCardView(city: City(
        id: "atlanta",
        nameJa: "アトランタ",
        color: .blue,
        x: 0.22,
        y: 0.4
    ))
}
