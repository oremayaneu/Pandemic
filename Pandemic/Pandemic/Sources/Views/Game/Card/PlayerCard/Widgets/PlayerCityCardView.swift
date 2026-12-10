import SwiftUI

struct PlayerCityCardView: View {
    let city: City

    var virusIcon: ImageResource {
        switch city.color {
        case .yellow: .virusYellow
        case .red: .virusRed
        case .blue: .virusBlue
        case .black: .virusBlack
        }
    }

    var body: some View {
        ZStack {
            // 背景：世界地図
            Image(.playerCardFront)
                .resizable()
                .scaledToFill()
                .clipped()

            VStack(spacing: 0) {
                // Header
                headerView

                Spacer()

                // Footer
                headerView.rotationEffect(.degrees(180))
            }
        }
        .frame(width: 100, height: 150)
        .overlay {
            Rectangle()
                .stroke(.gray, lineWidth: 1)
        }
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(city.color.swiftUIColor)
                .brightness(-0.4)
                .frame(height: 5)

            Rectangle()
                .fill(
                       LinearGradient(
                        gradient: Gradient(colors: [.white, city.color.swiftUIColor.opacity(0.4)]),
                           startPoint: .leading,
                           endPoint: .trailing
                       )
                   )
                .frame(height: 15)
                .overlay(alignment: .topLeading) {
                    Text(city.name)
                        .font(.system(size: 10))
                        .fontWeight(.bold)
                        .foregroundColor(city.color.swiftUIColor)
                        .padding(.leading, 5)
                        .brightness(-0.4)
                }

            Image(virusIcon)
                .resizable()
                .frame(width: 20, height: 20)
                .padding(5)
        }
    }
}

#Preview {
    PlayerCityCardView(
        city: City(
            id: "st_petersburg",
            nameJa: "サンクトペテルブルク",
            color: .blue,
            population: 4879000,
            x: 0.56,
            y: 0.25
        )
    )
}
