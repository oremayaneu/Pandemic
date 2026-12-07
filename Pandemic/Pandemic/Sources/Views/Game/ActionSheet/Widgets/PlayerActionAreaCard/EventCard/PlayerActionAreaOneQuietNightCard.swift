import SwiftUI

struct PlayerActionAreaOneQuietNightCard: View {
    let card: PlayerCard
    let title: String
    let message: String
    let showDiscardButton: Bool
    let discardHandler: () -> Void
    let completionHandler: () -> Void

    @State var showDialog = false

    var body: some View {
        PlayerCardFrontView(card: card)
            .onTapGesture {
                showDialog = true
            }
            .confirmationDialog(title, isPresented: $showDialog, titleVisibility: .visible) {
                Button("使用する", role: .confirm) {
                    completionHandler()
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
    }
}
