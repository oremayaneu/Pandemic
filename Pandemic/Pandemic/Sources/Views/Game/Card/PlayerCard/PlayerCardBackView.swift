import SwiftUI

struct PlayerCardBackView: View {
    var body: some View {
        Image(.playerCardBack)
            .resizable()
            .scaledToFit()
            .frame(width: 100, height: 150)
            .overlay {
                Rectangle()
                    .stroke(.gray, lineWidth: 1)
            }
    }
}

#Preview {
    PlayerCardBackView()
}
