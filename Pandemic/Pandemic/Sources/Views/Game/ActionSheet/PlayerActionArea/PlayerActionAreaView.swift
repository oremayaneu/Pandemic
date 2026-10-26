import SwiftUI

struct PlayerActionAreaView: View {
    @ObservedObject var viewModel: PlayerActionAreaViewModel

    var body: some View {
        HStack(alignment: .top) {
            // 手札エリア
            GeometryReader { geometry in
                let cardCount = viewModel.currentPlayerHand.count

                let screenWidth = geometry.size.width
                let displayableAreaWidth = screenWidth - 20 * 2 - 10
                let displayableCardCount = Int(displayableAreaWidth) / (100 + 8)

                if cardCount <= displayableCardCount {
                    HStack(spacing: 8) {
                        ForEach(viewModel.currentPlayerHand) { card in
                            PlayerCardFrontView(card: card)
                        }
                    }
                } else if cardCount > 1 {   // カード1枚なのに表示が入りきらないパターンを見切る
                    let distance =
                        (displayableAreaWidth - 100) / CGFloat(cardCount - 1)

                    ZStack(alignment: .topLeading) {
                        ForEach(
                            Array(viewModel.currentPlayerHand.enumerated()),
                            id: \.element.id
                        ) { index, card in
                            PlayerCardFrontView(card: card)
                                .offset(x: CGFloat(index) * distance)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)

            // アクションエリア
            VStack(alignment: .leading, spacing: 10) {
                Text("アクション: \(viewModel.actionCount)/4")
                    .foregroundColor(.white)
                    .font(.subheadline)
                HStack(spacing: 10) {
                    ActionButton(title: "駆けつける", action: {})
                    ActionButton(title: "直行便", action: {})
                    ActionButton(title: "シャトル", action: {})
                }
                HStack(spacing: 10) {
                    ActionButton(title: "チャーター", action: {})
                    ActionButton(title: "研究施設", action: {})
                    ActionButton(title: "治療", action: {})
                }
                HStack(spacing: 10) {
                    ActionButton(title: "知識共有", action: {})
                    ActionButton(title: "治療薬", action: {})
                    Button(action: { viewModel.finishActionPhase() }) {
                        Text("アクション終了")
                            .foregroundColor(.red)
                            .font(.caption)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                }
            }
            .frame(width: 300)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .frame(maxHeight: .infinity)
        .background(Color.gameActionSheetBackground)
    }
}

struct ActionButton: View {
    let title: String
    let action: () -> Void
    @State private var isDisabled = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isDisabled ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(6)
        }
        .disabled(isDisabled)
    }
}

#Preview {
    PlayerActionAreaView(viewModel: PlayerActionAreaViewModel())
}
