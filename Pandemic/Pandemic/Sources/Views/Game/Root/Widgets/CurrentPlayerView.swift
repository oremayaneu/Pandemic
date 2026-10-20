import SwiftUI

struct CurrentPlayerView: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(.playerPiece)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16)
            VStack(alignment: .leading, spacing: 0) {
                Text("Player1 のターン")
                    .font(.caption)
                    .foregroundColor(.white)
                    .fontWeight(.bold)
                Text("科学者")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(12)
        .background(Color.gameBoardBackground.opacity(0.6))
        .cornerRadius(8)
    }
}
