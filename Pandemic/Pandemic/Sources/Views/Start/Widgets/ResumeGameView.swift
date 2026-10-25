import SwiftUI

struct ResumeGameView: View {
    @ObservedObject var viewModel: StartViewModel

    var body: some View {
        VStack(spacing: 40) {
            VStack(alignment: .leading, spacing: 12) {
                Text("セーブデータ")
                    .font(.headline)

                if let saveInfo = viewModel.getSaveGameInfo() {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("プレイヤー数")
                                .foregroundColor(.gray)
                            Spacer()
                            Text("\(saveInfo.playerCount)人")
                                .fontWeight(.semibold)
                        }

                        HStack {
                            Text("現在のプレイヤー")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(saveInfo.currentTurn)
                                .fontWeight(.semibold)
                        }

                        HStack {
                            Text("アウトブレイク")
                                .foregroundColor(.gray)
                            Spacer()
                            Text("\(saveInfo.outbreakCount)/8")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("セーブデータがありません")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
                }
            }

            Spacer()

            Button(action: {
                viewModel.resumeGameButtonTapped()
            }) {
                Text("ゲームを再開")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.hasGameInProgress ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .disabled(!viewModel.hasGameInProgress)
        }
        .padding()
        .foregroundColor(.white)
        .background(Color.gameBoardBackground)
    }
}

#Preview {
    ResumeGameView(viewModel: StartViewModel())
}
