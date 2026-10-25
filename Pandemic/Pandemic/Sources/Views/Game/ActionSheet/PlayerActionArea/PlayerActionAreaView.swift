import SwiftUI

struct PlayerActionAreaView: View {
    @ObservedObject var viewModel: PlayerActionAreaViewModel

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("アクション: \(viewModel.actionCount)/4")
                    .foregroundColor(.white)
                Spacer()
                Button(action: { viewModel.finishActionPhase() }) {
                    Text("アクション終了")
                        .foregroundColor(.red)
                }
            }
            .font(.subheadline)

            // アクションボタン
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    ActionButton(title: "駆けつける", action: {})
                    ActionButton(title: "直行便", action: {})
                    ActionButton(title: "シャトル", action: {})
                    ActionButton(title: "チャーター", action: {})
                }
                HStack(spacing: 10) {
                    ActionButton(title: "研究施設", action: {})
                    ActionButton(title: "治療", action: {})
                    ActionButton(title: "知識共有", action: {})
                    ActionButton(title: "治療薬", action: {})
                }
            }

            // 手札表示
            HStack(spacing: 8) {
                ForEach(viewModel.currentPlayerHand) { card in
                    PlayerCardFrontView(card: card)
                }
            }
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
