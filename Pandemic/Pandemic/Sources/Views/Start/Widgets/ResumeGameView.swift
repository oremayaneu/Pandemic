import SwiftUI

struct ResumeGameView: View {
    @ObservedObject var viewModel: StartViewModel

    var body: some View {
        VStack(spacing: 40) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("セーブデータ")
                            .font(.headline)

                        // TODO: セーブデータがある場合は表示
                        VStack(alignment: .leading, spacing: 8) {
                            Text("セーブデータがありません")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(uiColor: .systemGray6))
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
            .frame(maxHeight: .infinity)

            Button(action: {
                viewModel.resumeGameButtonTapped()
            }) {
                Text("ゲームを再開")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .disabled(true)
            .fullScreenCover(isPresented: $viewModel.isNavigatingToGame) {
                GameView()
            }
        }
        .padding()
        .foregroundColor(.white)
        .background(Color.gameBoardBackground)
    }
}

#Preview {
    ResumeGameView(viewModel: StartViewModel())
}
