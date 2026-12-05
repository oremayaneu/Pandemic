import SwiftUI

struct PlayerActionAreaAirliftCard: View {
    let card: PlayerCard
    let title: String
    let message: String
    let showDiscardButton: Bool
    let discardHandler: () -> Void
    let completionHandler: (String, String) -> Void

    let players: [Player]
    let cities: [City]

    @State var showDialog = false
    @State var showPlayerDialog = false
    @State var showCityDialog = false
    @State var selectedPlayerID: String?

    var body: some View {
        PlayerCardFrontView(card: card)
            .onTapGesture {
                showDialog = true
            }
            .confirmationDialog(title, isPresented: $showDialog, titleVisibility: .visible) {
                Button("使用する", role: .confirm) {
                    showPlayerDialog = true
                }
                if showDiscardButton {
                    Button("捨てる", role: .destructive) {
                        discardHandler()
                    }
                }
                Button("閉じる", role: .close) {}
            } message: {
                Text(message)
            }
            .confirmationDialog(title, isPresented: $showPlayerDialog, titleVisibility: .visible) {
                ForEach(players) { player in
                    Button(player.name, role: .confirm) {
                        selectedPlayerID = player.id
                        showCityDialog = true
                    }
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("移動させるプレイヤーを選択")
            }
            .confirmationDialog(title, isPresented: $showCityDialog, titleVisibility: .visible) {
                ForEach(cities) { city in
                    Button(city.name, role: .confirm) {
                        guard let selectedPlayerID else { return }
                        completionHandler(selectedPlayerID, city.id)
                    }
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("移動先の都市を選択")
            }
    }
}
