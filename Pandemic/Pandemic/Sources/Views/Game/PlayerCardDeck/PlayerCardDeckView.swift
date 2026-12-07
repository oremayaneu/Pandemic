import SwiftUI

struct PlayerCardDeckView: View {
    @StateObject private var viewModel = PlayerCardDeckViewModel()

    var body: some View {
        HStack(spacing: 20) {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(.white, lineWidth: 2)
                    .frame(width: 100, height: 150)
                    .background(Color.gameBoardBackground.opacity(0.6))

                if viewModel.drawPileCount > 0 { PlayerCardBackView() }

                Text("x\(viewModel.drawPileCount)")
                    .fontWeight(.bold)
                    .padding(.horizontal, 5)
                    .background(.black.opacity(0.5))
            }

            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(.white, lineWidth: 2)
                    .frame(width: 100, height: 150)
                    .background(Color.gameBoardBackground.opacity(0.6))

                if viewModel.discardPileCount > 0 { PlayerCardFrontView(card: viewModel.discardCards.last!) }

                Text("x\(viewModel.discardPileCount)")
                    .fontWeight(.bold)
                    .padding(.horizontal, 5)
                    .background(.black.opacity(0.5))
            }
            .onTapGesture {
                viewModel.discardPileTapped()
            }
            .popover(isPresented: $viewModel.showDiscardPopover) {
                ScrollView {
                    VStack() {
                        ForEach(viewModel.discardPileIDs.reversed(), id: \.self) { cardID in
                            let playerCard = PlayerCard(id: cardID)
                            switch playerCard.type {
                            case .city:
                                if let city = viewModel.getCity(from: cardID) {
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
                            case .event:
                                if let event = Event.from(cardID) {
                                    Text(event.title)
                                        .padding(.horizontal, 20)
                                        .frame(width: 300, height: 40, alignment: .leading)
                                }
                            case .epidemic:
                                EmptyView()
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
    PlayerCardDeckView()
}
