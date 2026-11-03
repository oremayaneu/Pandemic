import SwiftUI

struct CurrentPlayerView: View {
    @StateObject private var viewModel = CurrentPlayerViewModel()

    var body: some View {
        HStack(spacing: 6) {
            Image(.playerPiece)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16)
                .colorMultiply(viewModel.currentPlayer?.role.color ?? .white)
            VStack(alignment: .leading, spacing: 0) {
                Text("\(viewModel.currentPlayer?.name ?? "Unknown") のターン")
                    .font(.caption)
                    .foregroundColor(.white)
                    .fontWeight(.bold)
                Text(viewModel.currentPlayer?.role.displayName ?? "")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(12)
        .background(Color.gameBoardBackground.opacity(0.6))
        .cornerRadius(8)
    }
}
