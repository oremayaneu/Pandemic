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

                if viewModel.discardPileCount > 0 { InfectionCardFrontView(cityId: viewModel.discardPileIDs.last!) }

                Text("x\(viewModel.discardPileCount)")
                    .fontWeight(.bold)
                    .padding(.horizontal, 5)
                    .background(.black.opacity(0.5))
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
