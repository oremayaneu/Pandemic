import SwiftUI

struct CurrentPlayerView: View {
    let player: Player?

    var body: some View {
        HStack(spacing: 6) {
            Image(.playerPiece)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16)
            VStack(alignment: .leading, spacing: 0) {
                Text("\(player?.name ?? "Unknown") のターン")
                    .font(.caption)
                    .foregroundColor(.white)
                    .fontWeight(.bold)
                Text(player?.role.displayName ?? "")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(12)
        .background(Color.gameBoardBackground.opacity(0.6))
        .cornerRadius(8)
    }
}
