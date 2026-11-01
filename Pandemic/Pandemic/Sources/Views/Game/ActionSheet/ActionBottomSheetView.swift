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

            if let players = viewModel.players,
               let playerHandList = viewModel.playerHandList,
               let currentTurn = viewModel.currentTurn
            {
                TabView {
                    ForEach(players) { player in
                        PlayerActionAreaView(
                            player: player,
                            playerHand: playerHandList[player.id] ?? [],
                            currentTurn: currentTurn,
                            actionHandler: { action, targetID in
                                viewModel.playerActionTapped(action, sourcePlayerID: player.id, targetPlayerID: targetID)
                            },
                            finishActionHandler: { viewModel.finishActionTapped() }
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
