import SwiftUI

struct ActionBottomSheetView: View {
    @StateObject private var playerActionViewModel = PlayerActionAreaViewModel()
    @StateObject private var otherPlayersViewModel = OtherPlayersAreaViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // ドラッグハンドル
            Capsule()
                .fill(Color.gray.opacity(0.5))
                .frame(width: 40, height: 5)
                .padding(.vertical, 5)

            TabView {
                PlayerActionAreaView(viewModel: playerActionViewModel)
                    .tabItem {
                        Label("自分の手札とアクション", systemImage: "play.fill")
                    }

                OtherPlayersAreaView(viewModel: otherPlayersViewModel)
                    .tabItem {
                        Label("他プレイヤーの手札", systemImage: "person.2.fill")
                    }
            }
        }
        .background(Color.gameActionSheetBackground)
    }
}

#Preview {
    ActionBottomSheetView()
}
