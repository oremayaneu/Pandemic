import SwiftUI

struct PlayerActionAreaForecastCard: View {
    let card: PlayerCard
    let title: String
    let message: String
    let showDiscardButton: Bool
    let discardHandler: () -> Void
    let completionHandler: ([City]) -> Void

    @State var topCityCards: [City]

    @State var showDialog = false
    @State var showSortCardSheet = false

    var body: some View {
        PlayerCardFrontView(card: card)
            .onTapGesture {
                showDialog = true
            }
            .confirmationDialog(title, isPresented: $showDialog, titleVisibility: .visible) {
                Button("使用する", role: .confirm) {
                    // ダイアログとシートが干渉することがあるため、明示的にfalseに倒す
                    showDialog = false
                    showSortCardSheet = true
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
            .sheet(isPresented: $showSortCardSheet) {
                SortableForecastSheetView(completionHandler: completionHandler, topCityCards: topCityCards)
                    .presentationBackground(.regularMaterial)   // シート内の要素が白飛びするのを回避
            }
    }
}
