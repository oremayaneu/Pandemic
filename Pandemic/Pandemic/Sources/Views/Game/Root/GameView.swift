import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                MapView()

                VStack(alignment: .leading, spacing: 0) {
                    // 画面上部コンポーネント
                    GeometryReader { geometry in
                        let isHorizonLayout = geometry.size.width > 1000

                        HStack(alignment: .top, spacing: 20) {
                            CurrentPlayerView()
                            Spacer()
                            VirusCubeRemainingView()
                            if isHorizonLayout { InfectionRateView() }
                            VStack(alignment: .center) {
                                InfectionCardDeckView()
                                if !isHorizonLayout { InfectionRateView() }
                            }
                        }
                    }

                    Spacer()

                    // 画面下部コンポーネント
                    HStack(alignment: .bottom, spacing: 20) {
                        OutbreakView()
                        Spacer()
                        CuresFoundView()
                        PlayerCardDeckView()
                        TurnDescriptionView()
                    }
                }
                .padding(.horizontal)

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
                Button("終了", role: .destructive) {
                    dismiss()
                }
            }
        }
    }
}


#Preview {
    GameView()
        .preferredColorScheme(nil)
}
