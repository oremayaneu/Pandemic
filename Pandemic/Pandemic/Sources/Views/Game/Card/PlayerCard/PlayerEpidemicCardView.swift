import SwiftUI

struct PlayerEpidemicCardView: View {
    var body: some View {
        ZStack {
            Image(.epidemicCard)
                .resizable()
                .scaledToFit()
                .overlay {
                    Rectangle()
                        .stroke(.gray, lineWidth: 1)
                }
            VStack {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundColor(.red)
                        .font(.caption)
                    Text("エピデミック")
                        .foregroundColor(.white)
                        .font(.caption2)
                        .fontWeight(.heavy)
                }
                Rectangle()
                    .foregroundColor(.orange.opacity(0.8))
                    .frame(height: 2)
                    .padding(.bottom, 5)
                VStack(alignment: .leading) {
                    Text("1. 感染率の上昇")
                        .foregroundColor(.white)
                        .font(.system(size: 8))
                        .fontWeight(.bold)
                    Text("感染率マーカーを1スペース分進める。")
                        .foregroundColor(.yellow)
                        .font(.system(size: 4))
                        .padding(.bottom, 1)
                        .padding(.leading, 8)
                    Text("2. 感染")
                        .foregroundColor(.white)
                        .font(.system(size: 8))
                        .fontWeight(.bold)
                    Text("感染カードの山札の一番下のカード1枚を\n引き、そのカードの都市にカードに表示さ\nれている色の病原体コマ3個を置く。そのカ\nードは捨て札に置く。")
                        .foregroundColor(.yellow)
                        .font(.system(size: 4))
                        .padding(.bottom, 1)
                        .padding(.leading, 8)
                    Text("3. 度合いの増加")
                        .foregroundColor(.white)
                        .font(.system(size: 8))
                        .fontWeight(.bold)
                    Text("感染カードの捨て札をシャッフルし、感染カ\nードの山札の上に乗せる。")
                        .foregroundColor(.yellow)
                        .font(.system(size: 4))
                        .padding(.bottom, 1)
                        .padding(.leading, 8)
                    Spacer()
                }
            }
            .padding(.vertical, 15)
        }
        .frame(width: 100, height: 150)
    }
}

#Preview {
    PlayerEpidemicCardView()
}
