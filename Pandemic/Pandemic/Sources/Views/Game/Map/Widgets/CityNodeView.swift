import SwiftUI

struct CityNodeView: View {
    let city: City
    let cityState: CityState
    let playersInCity: [Player]

    private var totalCubes: Int {
        cityState.cubes.values.reduce(0, +)
    }

    private var anglePerCube: CGFloat {
        guard totalCubes > 1 else { return 0 }
        return 180 / CGFloat(totalCubes - 1)
    }

    private var color: Color {
        city.color.swiftUIColor
    }

    private func cubeImage(for color: VirusColor) -> ImageResource {
        switch color {
        case .blue:
            return .cubeBlue
        case .yellow:
            return .cubeYellow
        case .black:
            return .cubeBlack
        case .red:
            return .cubeRed
        }
    }


    var body: some View {
        ZStack {
            // キューブを周囲に配置
            if totalCubes > 0 {
                Canvas { context, size in
                    let centerX = size.width / 2
                    let centerY = size.height / 2
                    let radius: CGFloat = 20
                    let cubeSize: CGFloat = 18

                    var cubeIndex = 0
                    for color in VirusColor.allCases {
                        let count = cityState.cubes[color] ?? 0
                        for _ in 0..<count {
                            let startAngle: CGFloat = 270  // 9時の位置
                            let angle = startAngle + CGFloat(cubeIndex) * anglePerCube
                            let radians = angle * .pi / 180

                            let x = centerX + radius * cos(radians - .pi / 2)
                            let y = centerY + radius * sin(radians - .pi / 2)

                            let rect = CGRect(
                                x: x - cubeSize / 2,
                                y: y - cubeSize / 2,
                                width: cubeSize,
                                height: cubeSize
                            )

                            let imageResource = cubeImage(for: color)
                            context.draw(Image(imageResource), in: rect)

                            cubeIndex += 1
                        }
                    }
                }
            }

            // ノード（ZStack の中心に固定）
            Circle()
                .fill(color)
                .frame(width: 15, height: 15)
                .overlay {
                    Circle()
                        .stroke(.white, lineWidth: 1.5)
                }

            // 研究施設（ノードに重ねる）
            if cityState.hasResearchStation {
                Image(.researchStation)
                    .resizable()
                    .frame(width: 30, height: 30)
                    .offset(y: 5)
            }

            // プレイヤー駒（ノードに重ねる）
            if !playersInCity.isEmpty {
                HStack(spacing: 2) {
                    ForEach(playersInCity) { player in
                        Image(.playerPiece)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 14)
                            .colorMultiply(player.role.color)
                    }
                }
                .offset(y: -12)
            }

            // 都市名ラベル（下部に配置）
            Text(city.name)
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .offset(y: 20)
        }
    }
}
