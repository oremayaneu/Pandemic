import SwiftUI

struct InfectionRateView: View {
    @StateObject private var viewModel = InfectionRateViewModel()

    // マーカー移動offsetの計算（円の直径30 + 間隔8 = 38ピッチ）
    var offsetX: CGFloat {
        CGFloat(viewModel.infectionRatePosition - 4) * 38
    }

    var body: some View {
        VStack(alignment: .center, spacing: 5) {
            ZStack(alignment: .center) {
                HStack(spacing: 8) {
                    ForEach(1...7, id: \.self) { position in
                        VStack(spacing: 2) {
                            Circle()
                                .stroke(Color.infectionTheme, lineWidth: 2)
                                .frame(width: 30, height: 30)
                            Text("\(InfectionRateTable.rate(at: position))")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    }
                }

                ZStack {
                    Circle()
                        .fill(Color.infectionTheme)
                        .frame(width: 30, height: 30)
                    Image(.infectionRateIcon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 28, height: 28)
                }
                .offset(x: offsetX, y: -8)
            }
            .padding(.top, 10)
            .padding(.horizontal, 10)
            .animation(.easeInOut(duration: 0.5), value: viewModel.infectionRatePosition)

            Text("感染率表")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.bottom, 5)
        }
        .background(Color.infectionBackground.opacity(0.6))
        .cornerRadius(8)
    }
}

#Preview {
    InfectionRateView()
}
