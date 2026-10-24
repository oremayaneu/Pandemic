import SwiftUI

struct PlayerEventCardView: View {
    let event: Event

    var body: some View {
        VStack {
            Text(event.title)
                .font(.headline)
                .foregroundColor(.white)

            Spacer()

            Text("TODO: イベントカード画像")
                .font(.caption)
                .foregroundColor(.gray)

            Spacer()
        }
        .frame(width: 100, height: 150)
        .background(.black)
        .border(.white, width: 1)
    }
}

#Preview {
    PlayerEventCardView(event: .airlift)
}
