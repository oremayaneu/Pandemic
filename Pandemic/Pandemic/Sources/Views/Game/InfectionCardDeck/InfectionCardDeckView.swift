import SwiftUI

struct InfectionCardDeckView: View {
    @StateObject private var viewModel = InfectionCardDeckViewModel()

    var body: some View {
        HStack(spacing: 20) {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.infectionBackground.opacity(0.6))
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.infectionTheme, lineWidth: 2)

                if viewModel.drawPileCount > 0 { InfectionCardBackView() }

                Text("x\(viewModel.drawPileCount)")
                    .fontWeight(.bold)
                    .padding(.horizontal, 5)
                    .background(.black.opacity(0.5))
            }
            .frame(width: 150, height: 100)

            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.infectionBackground.opacity(0.6))
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.infectionTheme, lineWidth: 2)

                if viewModel.discardPileCount > 0,
                   let city = viewModel.getCity(from: viewModel.discardPileIDs.last!) {
                    InfectionCardFrontView(city: city)
                }

                Text("x\(viewModel.discardPileCount)")
                    .fontWeight(.bold)
                    .padding(.horizontal, 5)
                    .background(.black.opacity(0.5))
            }
            .frame(width: 150, height: 100)
            .onTapGesture {
                viewModel.discardPileTapped()
            }
            .popover(isPresented: $viewModel.showDiscardPopover) {
                ScrollView {
                    VStack() {
                        ForEach(viewModel.discardPileIDs.reversed(), id: \.self) { cityID in
                            if let city = viewModel.getCity(from: cityID) {
                                Label {
                                    Text(city.name)
                                } icon: {
                                    Image(city.color.cubeImage)
                                        .resizable()
                                        .frame(width: 20, height: 20)
                                }
                                .padding(.horizontal, 20)
                                .frame(width: 300, height: 40, alignment: .leading)
                            }
                        }
                    }
                    .padding(.vertical, 10)
                }
                .background(Color.gameBoardBackground.opacity(0.9))
                .frame(width: 300)
                .frame(maxHeight: 400)
            }
        }
        .font(.caption)
        .foregroundColor(.white)
    }
}

#Preview {
    InfectionCardDeckView()
}
