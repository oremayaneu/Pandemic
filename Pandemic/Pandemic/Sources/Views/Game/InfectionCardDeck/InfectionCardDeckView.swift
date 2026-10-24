import SwiftUI

struct InfectionCardDeckView: View {
    @StateObject private var viewModel = InfectionCardDeckViewModel()

    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.infectionBackground.opacity(0.6))
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.infectionTheme, lineWidth: 2)
                VStack(spacing: 2) {
                    Text("感染カード")
                    Text("山札置き場")
                    Text("\(viewModel.deckCount)枚")
                        .fontWeight(.bold)
                }
            }
            .frame(width: 150, height: 100)

            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.infectionBackground.opacity(0.6))
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.infectionTheme, lineWidth: 2)
                VStack(spacing: 2) {
                    Text("感染カード")
                    Text("捨て札置き場")
                    Text("\(viewModel.discardPileCount)枚")
                        .fontWeight(.bold)
                }
            }
            .frame(width: 150, height: 100)
        }
        .font(.caption)
        .foregroundColor(.white)
    }
}

#Preview {
    InfectionCardDeckView()
}
