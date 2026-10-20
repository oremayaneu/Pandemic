import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()

    var body: some View {
        ZStack {
            MapView()

            VStack(alignment: .leading, spacing: 0) {
                // 画面上部コンポーネント
                HStack(alignment: .top, spacing: 20) {
                    HStack(spacing: 6) {
                        Image(.playerPiece)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 16)
                        VStack(alignment: .leading, spacing: 0) {
                            Text("\(viewModel.currentPlayerID) のターン")
                                .font(.caption)
                                .foregroundColor(.white)
                                .fontWeight(.bold)
                            Text(viewModel.currentPlayerRole)
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(12)
                    .background(Color.gameBoardBackground.opacity(0.6))
                    .cornerRadius(8)
                    Spacer()
                    VirusCubeRemainingView()
                    VStack(alignment: .center) {
                        InfectionDeckView()
                        InfectionRateView()
                    }
                }

                Spacer()

                // 画面下部コンポーネント
                HStack(alignment: .bottom, spacing: 20) {
                    OutbreakView()
                    Spacer()
                    CuresFoundView()
                    PlayerCardDeckView()
                    VStack(alignment: .leading) {
                        Text("ゲームのターン")
                            .foregroundColor(.white)
                        Divider()
                            .background(.white)
                            .padding(.horizontal, -15) // paddingを5にするための調整
                        Text("1. 4つのアクションを実行")
                            .foregroundColor(.white)
                        Text("2. プレイヤーカード2枚を引く\n  ・エピデミックの解決\n  ・手札を7枚以下にする")
                            .foregroundColor(.white)
                        Text("3. 感染の処理")
                            .foregroundColor(.white)
                    }
                    .font(.caption)
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .frame(width: 200)
                    .background(Color.gameBoardBackground.opacity(0.6))
                }
            }
            .padding()

            if viewModel.showPlayerInfo {
                VStack {
                    HStack {
                        Text("プレイヤー情報")
                            .font(.headline)
                            .fontWeight(.bold)

                        Spacer()

                        Button(action: { viewModel.showPlayerInfo = false }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(12)
                    .background(Color.white)

                    PlayerCardsAreaView()
                        .frame(maxHeight: .infinity)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.white)
                .cornerRadius(12)
                .padding(12)
            }
        }
        .toolbar {
#if os(iOS)
            ToolbarItem(placement: .topBarLeading) {
                Button(action: { viewModel.showExitConfirmation = true }) {
                    Image(systemName: "xmark")
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    Button(action: {}) {
                        Image(systemName: "questionmark.circle.fill")
                    }

                    Button(action: { viewModel.showPlayerInfo = true }) {
                        Image(systemName: "person.2.fill")
                    }
                }
            }
#else
            ToolbarItem(placement: .automatic) {
                Button(action: { viewModel.showExitConfirmation = true }) {
                    Image(systemName: "xmark")
                }
            }

            ToolbarItem(placement: .automatic) {
                HStack(spacing: 12) {
                    Button(action: {}) {
                        Image(systemName: "questionmark.circle.fill")
                    }

                    Button(action: { viewModel.showPlayerInfo = true }) {
                        Image(systemName: "person.2.fill")
                    }
                }
            }
#endif
        }
        .alert("ゲームを終了しますか？", isPresented: $viewModel.showExitConfirmation) {
            Button("キャンセル", role: .cancel) {}
            Button("終了", role: .destructive) {}
        }
    }
}

#Preview {
    GameView()
        .preferredColorScheme(nil)
}
