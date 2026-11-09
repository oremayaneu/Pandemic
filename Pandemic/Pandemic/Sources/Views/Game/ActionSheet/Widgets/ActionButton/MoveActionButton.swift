import SwiftUI

struct MoveActionButton: View {
    let key: PlayerAction
    let isDisabled: Bool
    let cities: [City]
    let handler: (String) -> Void

    @State var showDialog = false

    var body: some View {
        Button(action: {
            showDialog = true
        }) {
            Text(key.rawValue)
                .font(.caption)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isDisabled ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(6)
        }
        .confirmationDialog(key.rawValue, isPresented: $showDialog, titleVisibility: .visible) {
            if isDisabled {
                Button("閉じる", role: .close) {}
            } else {
                ForEach(cities) { city in
                    Button(city.name) {
                        handler(city.id)
                    }
                }
            }
        } message: {
            Text(key.description)
        }
    }
}
