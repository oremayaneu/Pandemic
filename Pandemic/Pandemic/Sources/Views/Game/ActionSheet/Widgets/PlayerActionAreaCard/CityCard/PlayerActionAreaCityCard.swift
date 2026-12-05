import SwiftUI

struct PlayerActionAreaCityCard: View {
    let card: PlayerCard
    let title: String
    let showDiscardButton: Bool
    let discardHandler: () -> Void

    @State var showDialog = false

    var body: some View {
        PlayerCardFrontView(card: card)
            .onTapGesture {
                showDialog = true
            }
            .confirmationDialog(title, isPresented: $showDialog, titleVisibility: .visible) {
                if showDiscardButton {
                    Button("捨てる", role: .destructive) {
                        discardHandler()
                    }
                }
                Button("閉じる", role: .close) {}
            }
    }
}
