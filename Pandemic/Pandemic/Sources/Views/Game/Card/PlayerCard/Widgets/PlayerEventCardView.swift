import SwiftUI

struct PlayerEventCardView: View {
    let event: Event

    var body: some View {
        ZStack {
            Image(.eventCard)
                .resizable()
                .scaledToFit()

            Text("イベント")
                .font(.system(size: 6))
                .foregroundColor(.black)
                .offset(x: -30, y: -63)

            Text(event.title)
                .font(.system(size: 9))
                .fontWeight(.bold)
                .foregroundColor(.red)
                .rotationEffect(Angle(degrees: -5))
                .offset(y: -58)

            Text(event.description)
                .font(.system(size: 4))
                .frame(width: 78)
                .foregroundColor(.black)
                .offset(y: 52)

            Image(event.imageResource)
                .resizable()
                .scaledToFit()
        }
        .frame(width: 100, height: 150)
        .overlay {
            Rectangle()
                .stroke(.gray, lineWidth: 1)
        }
    }
}

#Preview {
    PlayerEventCardView(event: .governmentGrant)
}
