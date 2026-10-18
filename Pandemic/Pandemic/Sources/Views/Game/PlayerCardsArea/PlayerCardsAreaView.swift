import SwiftUI

struct PlayerCardsAreaView: View {
    @StateObject private var viewModel = PlayerCardsAreaViewModel()

    var body: some View {
        HStack(spacing: 12) {
            ForEach(viewModel.players) { player in
                PlayerCardBoxView(
                    playerID: player.id,
                    role: player.role,
                    location: player.location,
                    color: colorFromString(player.color),
                    isCurrentPlayer: player.isCurrentPlayer
                )
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(8)
    }

    private func colorFromString(_ colorName: String) -> Color {
        switch colorName {
        case "blue": return .blue
        case "yellow": return .yellow
        case "black": return .black
        case "red": return .red
        default: return .gray
        }
    }
}

#Preview {
    PlayerCardsAreaView()
        .frame(height: 160)
        .padding()
}
