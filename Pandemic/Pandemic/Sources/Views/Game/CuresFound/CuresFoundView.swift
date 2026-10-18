import SwiftUI

struct CuresFoundView: View {
    @StateObject private var viewModel = CuresFoundViewModel()

    var body: some View {
        VStack(alignment: .center, spacing: 8) {
            Text("治療薬の発見")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Grid() {
                GridRow {
                    Image(.virusYellow)
                        .resizable()
                        .frame(width: 20, height: 20)
                    Image(.virusRed)
                        .resizable()
                        .frame(width: 20, height: 20)
                    Image(.virusBlue)
                        .resizable()
                        .frame(width: 20, height: 20)
                    Image(.virusBlack)
                        .resizable()
                        .frame(width: 20, height: 20)
                }
                .frame(maxWidth: .infinity)
                GridRow {
                    CureIcon(color: .yellow, isCured: viewModel.curesFound["yellow"] ?? false)
                    CureIcon(color: .red, isCured: viewModel.curesFound["red"] ?? false)
                    CureIcon(color: .blue, isCured: viewModel.curesFound["blue"] ?? false)
                    CureIcon(color: .black, isCured: viewModel.curesFound["black"] ?? false)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(12)
        .background(Color.gameBoardBackground.opacity(0.6))
        .cornerRadius(8)
        .frame(width: 150)
    }
}

#Preview {
    CuresFoundView()
}
