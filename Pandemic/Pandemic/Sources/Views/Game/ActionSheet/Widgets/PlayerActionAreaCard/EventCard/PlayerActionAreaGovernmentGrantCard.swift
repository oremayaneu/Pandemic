import SwiftUI

struct PlayerActionAreaGovernmentGrantCard: View {
    let card: PlayerCard
    let title: String
    let message: String
    let showDiscardButton: Bool
    let discardHandler: () -> Void
    let completionHandler: (String, String?) -> Void

    let buildableCities: [City]
    let buildedCities: [City]
    let needsRemoveResearchStation: Bool

    @State var showDialog = false
    @State var showRemoveCityDialog = false
    @State var showBuildCityDialog = false
    @State var selectedRemoveCityID: String?

    var body: some View {
        PlayerCardFrontView(card: card)
            .onTapGesture {
                showDialog = true
            }
            .confirmationDialog(title, isPresented: $showDialog, titleVisibility: .visible) {
                Button("使用する", role: .confirm) {
                    if needsRemoveResearchStation {
                        showRemoveCityDialog = true
                    } else {
                        showBuildCityDialog = true
                    }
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
            .confirmationDialog(title, isPresented: $showRemoveCityDialog, titleVisibility: .visible) {
                ForEach(buildedCities) { city in
                    Button(city.name, role: .destructive) {
                        showBuildCityDialog = true
                        selectedRemoveCityID = city.id
                    }
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("調査基地の数が上限に達しているため、操作を続けるには任意の基地を取り除く必要があります。取り除く基地を選択")
            }
            .confirmationDialog(title, isPresented: $showBuildCityDialog, titleVisibility: .visible) {
                ForEach(buildableCities) { city in
                    Button(city.name, role: .confirm) {
                        completionHandler(city.id, selectedRemoveCityID)
                    }
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("調査基地を新設する都市を選択")
            }
    }
}
