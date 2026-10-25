import SwiftUI

struct OtherPlayersAreaView: View {
    @ObservedObject var viewModel: OtherPlayersAreaViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("プレイヤー手札")
                .font(.headline)
                .padding(.horizontal)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(viewModel.otherPlayersHand, id: \.id) { player in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(player.id)
                                    .font(.headline)
                                Spacer()
                                Text("カード: \(player.hand.count)枚")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }

                            ScrollView(.horizontal) {
                                HStack(spacing: -30) {
                                    ForEach(Array(player.hand.enumerated()), id: \.element.id) { index, card in
                                        CardView(card: card)
                                            .zIndex(Double(index))
                                    }
                                }
                                .padding(.horizontal, 4)
                            }
                            .frame(height: 100)
                        }
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(8)
                    }
                }
                .padding(.horizontal)
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .frame(maxHeight: .infinity)
        .background(Color.gameActionSheetBackground)
    }
}

#Preview {
    OtherPlayersAreaView(viewModel: OtherPlayersAreaViewModel())
}
