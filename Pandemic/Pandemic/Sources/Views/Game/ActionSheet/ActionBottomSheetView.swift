import SwiftUI

struct ActionBottomSheetView: View {
    @StateObject private var viewModel = ActionBottomSheetViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // ドラッグハンドル
            Capsule()
                .fill(Color.gray.opacity(0.5))
                .frame(width: 40, height: 5)
                .padding(.vertical, 5)

            if let players = viewModel.players {
                TabView {
                    ForEach(players) { player in
                        PlayerActionAreaView(
                            player: player,
                            viewModel: viewModel
                        )
                            .tabItem {
                                Label("\(player.id)", systemImage: "person")
                            }
                    }
                }
            }
        }
        .background(Color.gameActionSheetBackground)
    }
}

#Preview {
    ActionBottomSheetView()
}
