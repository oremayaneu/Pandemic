import SwiftUI

struct PlayerCardDeckView: View {
    @StateObject private var viewModel = PlayerCardDeckViewModel()

    var body: some View {
        HStack(spacing: 20) {
            RoundedRectangle(cornerRadius: 4)
                .stroke(.white, lineWidth: 2)
                .frame(width: 100, height: 150)
                .overlay(
                    VStack(spacing: 2) {
                        Text("プレイヤーカード")
                        Text("山札置き場")
                        Text("\(viewModel.deckCount)枚")
                            .fontWeight(.bold)
                    }
                )
                .background(Color.gameBoardBackground.opacity(0.6))
            RoundedRectangle(cornerRadius: 4)
                .stroke(.white, lineWidth: 2)
                .frame(width: 100, height: 150)
                .overlay(
                    VStack(spacing: 2) {
                        Text("プレイヤーカード")
                        Text("捨て札置き場")
                        Text("\(viewModel.discardPileCount)枚")
                            .fontWeight(.bold)
                    }
                )
                .background(Color.gameBoardBackground.opacity(0.6))
        }
        .font(.caption)
        .foregroundColor(.white)
    }
}

#Preview {
    PlayerCardDeckView()
}
