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
        }
        .font(.caption)
        .foregroundColor(.white)
    }
}

#Preview {
    PlayerCardDeckView()
}
