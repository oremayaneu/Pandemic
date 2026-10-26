import SwiftUI

struct TurnDescriptionView: View {
    @StateObject private var viewModel = TurnDescriptionViewModel()
    @State private var isBlinking = false

    var body: some View {
        VStack(alignment: .leading) {
            Text("ゲームのターン")
                .foregroundColor(.white)
            Divider()
                .background(.white)
                .padding(.horizontal, -15)
            Text("1. 4つのアクションを実行")
                .foregroundColor(viewModel.phase == .action ? (isBlinking ? .green : .white) : .white)
            Text("2. プレイヤーカード2枚を引く\n  ・エピデミックの解決\n  ・手札を7枚以下にする")
                .foregroundColor(viewModel.phase == .cardDraw ? (isBlinking ? .green : .white) : .white)
            Text("3. 感染の処理")
                .foregroundColor(viewModel.phase == .infection ? (isBlinking ? .green : .white) : .white)
        }
        .font(.caption)
        .padding(.horizontal, 20)
        .padding(.vertical, 5)
        .frame(width: 200)
        .background(Color.gameBoardBackground.opacity(0.6))
        .onAppear {
            startBlinking()
        }
        .onChange(of: viewModel.phase) { _, _ in
            startBlinking()
        }
    }

    private func startBlinking() {
        isBlinking = false
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            withAnimation {
                isBlinking.toggle()
            }
        }
    }
}
