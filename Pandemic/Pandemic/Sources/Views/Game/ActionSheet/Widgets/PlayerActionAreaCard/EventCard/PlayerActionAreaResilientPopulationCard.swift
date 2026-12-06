import SwiftUI

struct PlayerActionAreaResilientPopulationCard: View {
    let card: PlayerCard
    let title: String
    let message: String
    let showDiscardButton: Bool
    let discardHandler: () -> Void
    let completionHandler: (String) -> Void

    let removableCities: [City]

    @State var showDialog = false
    @State var showCityDialog = false

    var body: some View {
        PlayerCardFrontView(card: card)
            .onTapGesture {
                showDialog = true
            }
            .confirmationDialog(title, isPresented: $showDialog, titleVisibility: .visible) {
                Button("使用する", role: .confirm) {
                    showCityDialog = true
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
            .confirmationDialog(title, isPresented: $showCityDialog, titleVisibility: .visible) {
                ForEach(removableCities) { city in
                    Button(city.name) {
                        completionHandler(city.id)
                    }
                }
                Button("キャンセル", role: .cancel) {}
            }
    }
}
