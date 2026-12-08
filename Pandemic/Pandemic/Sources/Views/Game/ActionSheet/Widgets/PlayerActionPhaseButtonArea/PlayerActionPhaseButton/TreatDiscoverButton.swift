import SwiftUI

struct TreatDiscoverButton: View {
    let key: PlayerAction
    let isDisabled: Bool
    let colors: [VirusColor]
    let handler: (VirusColor) -> Void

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
                ForEach(colors, id: \.self) { virusColor in
                    Button(action: {
                        // ダイアログとシートが干渉することがあるため、明示的にfalseに倒す
                        showDialog = false
                        handler(virusColor)
                    }) {
                        Text(virusColor.rawValue)
                    }
                }
            }
        } message: {
            Text(key.description)
        }
    }
}
