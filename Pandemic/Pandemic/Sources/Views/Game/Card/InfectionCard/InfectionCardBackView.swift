import SwiftUI

struct InfectionCardBackView: View {
    var body: some View {
        Image(.infectionCardBack)
            .resizable()
            .scaledToFit()
            .frame(width: 150, height: 100)
            .overlay {
                Rectangle()
                    .stroke(.gray, lineWidth: 1)
            }
    }
}

#Preview {
    InfectionCardBackView()
}
