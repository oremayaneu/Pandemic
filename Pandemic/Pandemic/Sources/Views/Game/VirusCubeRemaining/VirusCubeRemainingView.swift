import SwiftUI

struct VirusCubeRemainingView: View {
    @StateObject private var viewModel = VirusCubeRemainingViewModel()

    var body: some View {
        VStack(alignment: .center, spacing: 12) {
            Text("ウイルスキューブ残数")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)

            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    HStack(spacing: 6) {
                        Image(systemName: "cube.fill")
                            .foregroundColor(VirusColor.yellow.swiftUIColor)
                        Text("\(viewModel.yellowCubesRemaining)")
                            .foregroundColor(.white)
                    }

                    HStack(spacing: 6) {
                        Image(systemName: "cube.fill")
                            .foregroundColor(VirusColor.red.swiftUIColor)
                        Text("\(viewModel.redCubesRemaining)")
                            .foregroundColor(.white)
                    }

                    HStack(spacing: 6) {
                        Image(systemName: "cube.fill")
                            .foregroundColor(VirusColor.blue.swiftUIColor)
                        Text("\(viewModel.blueCubesRemaining)")
                            .foregroundColor(.white)
                    }

                    HStack(spacing: 6) {
                        Image(systemName: "cube.fill")
                            .foregroundColor(VirusColor.black.swiftUIColor)
                        Text("\(viewModel.blackCubesRemaining)")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .font(.caption)
        .fontWeight(.bold)
        .padding()
        .background(Color.gameBoardBackground.opacity(0.6))
        .cornerRadius(8)
    }
}

#Preview {
    VirusCubeRemainingView()
}
