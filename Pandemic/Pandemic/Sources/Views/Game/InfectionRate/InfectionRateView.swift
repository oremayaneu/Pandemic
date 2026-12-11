import SwiftUI

struct InfectionRateView: View {
    @StateObject private var viewModel = InfectionRateViewModel()

    var body: some View {
        VStack(alignment: .center, spacing: 5) {
            HStack(spacing: 8) {
                ForEach(1...7, id: \.self) { position in
                    VStack(spacing: 2) {
                        ZStack {
                            Circle()
                                .stroke(Color.infectionTheme, lineWidth: 2)
                                .fill(position == viewModel.infectionRatePosition ? Color.infectionTheme : Color.clear)
                                .frame(width: 30, height: 30)

                            if position == viewModel.infectionRatePosition {
                                Image(.infectionRateIcon)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 28, height: 28)
                            }
                        }
                        Text("\(InfectionRateTable.rate(at: position))")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.top, 10)
            .padding(.horizontal, 10)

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
