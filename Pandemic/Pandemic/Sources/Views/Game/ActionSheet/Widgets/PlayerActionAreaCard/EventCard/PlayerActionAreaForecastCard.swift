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
                SortableForecastView(completionHandler: completionHandler, topCityCards: topCityCards)
                    .presentationBackground(.regularMaterial)   // シート内の要素が白飛びするのを回避
            }
    }
}

private struct SortableForecastView: View {
    let completionHandler: ([City]) -> Void

    @State var topCityCards: [City]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack {
                List {
                    ForEach(topCityCards) { city in
                        Label {
                            Text(city.name)
                                .foregroundColor(.primary)
                        } icon: {
                            Image(city.color.cubeImage)
                                .resizable()
                                .frame(width: 20, height: 20)
                        }
                    }
                    .onMove { source, destination in
                        topCityCards.move(
                            fromOffsets: source,
                            toOffset: destination
                        )
                    }
                }
                .scrollContentBackground(.hidden)
                .environment(\.editMode, .constant(.active))

                Text("※シートを閉じてゲーム盤面を確認できますが、予測の処理を完了するまで他操作は不可能です")
                    .foregroundColor(.white)
                    .font(.caption)
                    .padding(.vertical, 10)
            }
            .navigationTitle("感染カードの上から6枚の順番を変更")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        // TODO: 予測の処理を完了しないままシートを閉じた際、予測以外の操作を不可能にしたい
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("決定") {
                        completionHandler(topCityCards)
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .background(Color.black)
        }
        .interactiveDismissDisabled()
        .presentationDetents([.fraction(0.75)])
    }
}
