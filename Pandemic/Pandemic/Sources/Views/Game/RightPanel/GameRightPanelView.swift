import SwiftUI

enum GameTab: Hashable {
    case history
    case help
}

struct GameRightPanelView: View {
    @State private var selectedTab: GameTab = .history

    var body: some View {
        VStack(alignment: .center) {
            Picker("タブ", selection: $selectedTab) {
                Image(systemName: "clock")
                    .tag(GameTab.history)

                Image(systemName: "questionmark.circle")
                    .tag(GameTab.help)
            }
            .pickerStyle(.segmented)

            switch selectedTab {
            case .history:
                GameHistoryView()

            case .help:
                GameHelpView()
            }

            Spacer()
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 15)
    }
}
