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
                    CureIcon(color: VirusColor.yellow.swiftUIColor, status: viewModel.curesFound[.yellow] ?? .notFound)
                    CureIcon(color: VirusColor.red.swiftUIColor, status: viewModel.curesFound[.red] ?? .notFound)
                    CureIcon(color: VirusColor.blue.swiftUIColor, status: viewModel.curesFound[.blue] ?? .notFound)
                    CureIcon(color: VirusColor.black.swiftUIColor, status: viewModel.curesFound[.black] ?? .notFound)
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
