import SwiftUI

struct OutbreakView: View {
    @StateObject private var viewModel = OutbreakViewModel()

    // 1辺の長さ
    let outbreakContainerSize: CGFloat = 30

    // マーカー移動offsetの計算
    var direction: CGFloat {
        viewModel.outbreakCount % 2 == 0 ? -1 : 1
    }
    var sqrt2: CGFloat {
        sqrt(2)
    }
    var offsetX: CGFloat {
        outbreakContainerSize / sqrt2 * direction
    }
    var offsetY: CGFloat {
        outbreakContainerSize * sqrt2 * CGFloat(viewModel.outbreakCount)
    }

    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            Text("アウトブレイク")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)

            ZStack(alignment: .top) {
                VStack(alignment: .center, spacing: 30 * (sqrt(Double(2)) - 1)) {
                    ForEach(0...8, id: \.self) { idx in
                        // 各セル
                        ZStack(alignment: .center) {
                            Text(idx < 8 ? "\(idx)" : "☠️")
                                .foregroundColor(.white)

                            Rectangle()
                                .rotation(Angle(degrees: 45))
                                .fill(.clear)
                                .stroke(Color(red: 1, green: Double(8 - idx) / 8, blue: Double(8 - idx) / 8))
                                .frame(width: outbreakContainerSize, height: outbreakContainerSize)
                        }
                        .padding(idx % 2 == 0 ? .trailing : .leading, outbreakContainerSize * sqrt(Double(2)))
                    }
                }

                OutbreakIconView()
                    .offset(x: offsetX, y: offsetY)
            }
            .animation(.easeInOut(duration: 0.5), value: viewModel.outbreakCount)
        }
        .padding()
        .background(Color.gameBoardBackground.opacity(0.6))
    }
}

#Preview {
    OutbreakView()
}
