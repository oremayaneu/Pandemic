import SwiftUI

struct CardView: View {
    let card: PlayerCard

    var body: some View {
        VStack {
            Text(card.id)
                .font(.caption2)
                .lineLimit(1)
        }
        .frame(width: 60, height: 80)
        .background(Color.cyan.opacity(0.3))
        .cornerRadius(4)
        .border(Color.cyan, width: 1)
    }
}
