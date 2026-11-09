import SwiftUI

struct BuildResearchStationButton: View {
    let isDisabled: Bool
    let cities: [City]
    let needsRemoveStation: Bool
    let handler: (String?) -> Void

    @State var showDialog = false

    var body: some View {
        Button(action: {
            showDialog = true
        }) {
            Text(PlayerAction.buildResearchStation.rawValue)
                .font(.caption)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isDisabled ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(6)
        }
        .confirmationDialog(PlayerAction.buildResearchStation.rawValue, isPresented: $showDialog, titleVisibility: .visible) {
            if isDisabled {
                Button("閉じる", role: .close) {}
            } else {
                if needsRemoveStation {
                    ForEach(cities) { city in
                        Button("\(city.name)から移設") {
                            handler(city.id)
                        }
                    }
                } else {
                    Button("現在地に建設") {
                        handler(nil)
                    }
                }
            }
        } message: {
            Text(PlayerAction.buildResearchStation.description)
        }
    }
}
