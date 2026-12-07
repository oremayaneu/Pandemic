import SwiftUI

struct TurnDescriptionView: View {
    @StateObject private var viewModel = TurnDescriptionViewModel()

    var body: some View {
        VStack(alignment: .leading) {
            Text("ゲームのターン")
                .foregroundColor(.white)
            Divider()
                .background(.white)
                .padding(.horizontal, -15)
            Text("1. 4つのアクションを実行")
                .foregroundColor(viewModel.phase == .action ? .green : .white)
            Text("2. プレイヤーカード2枚を引く\n  ・エピデミックの解決\n  ・手札を7枚以下にする")
                .foregroundColor(viewModel.phase == .cardDraw ? .green : .white)
            Text("3. 感染の処理")
                .foregroundColor(viewModel.phase == .infection ? .green : .white)
        }
        .font(.caption)
        .padding(.horizontal, 20)
        .padding(.vertical, 5)
        .frame(width: 200)
        .background(Color.gameBoardBackground.opacity(0.6))
    }
}
