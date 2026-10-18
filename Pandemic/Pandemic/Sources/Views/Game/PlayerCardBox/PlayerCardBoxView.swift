import SwiftUI

struct PlayerCardBoxView: View {
    let playerID: String
    let role: String
    let location: String
    let color: Color
    let isCurrentPlayer: Bool

    private let handCardCount = 4

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(color)
                            .frame(width: 12, height: 12)
                        Text(playerID)
                            .font(.caption)
                            .fontWeight(.bold)
                    }
                    Text(role)
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                Spacer()
            }

            VStack(spacing: 4) {
                Text("位置")
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)

                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    .frame(height: 40)
                    .overlay(
                        Text(location)
                            .font(.caption2)
                            .fontWeight(.semibold)
                    )
            }

            VStack(spacing: 4) {
                Text("手札")
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 4) {
                    ForEach(0..<handCardCount, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 3)
                            .stroke(color.opacity(0.5), lineWidth: 1)
                            .frame(height: 20)
                    }
                }
            }

            if isCurrentPlayer {
                Text("ターン中")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(color)
                    .cornerRadius(4)
            }

            Spacer()
        }
        .padding(10)
        .background(isCurrentPlayer ? color.opacity(0.05) : Color.gray.opacity(0.05))
        .cornerRadius(6)
    }
}

#Preview {
    PlayerCardBoxView(
        playerID: "P1",
        role: "科学者",
        location: "アトランタ",
        color: .blue,
        isCurrentPlayer: true
    )
    .frame(width: 150, height: 160)
}
