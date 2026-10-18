import SwiftUI

struct OutbreakView: View {
    @StateObject private var viewModel = OutbreakViewModel()

    let outbreakContainerSize: CGFloat = 30

    var body: some View {
        VStack(alignment: .center) {
            Text("アウトブレイク")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.bottom, 8)

            ForEach(0...8, id: \.self) { idx in
                ZStack(alignment: .center) {
                    Text(idx < 8 ? "\(idx)" : "☠️")
                        .foregroundColor(.white)

                    Rectangle()
                        .rotation(Angle(degrees: 45))
                        .fill(viewModel.outbreakCount == idx ? .infectionTheme : .clear)
                        .stroke(Color(red: 1, green: Double(8 - idx) / 8, blue: Double(8 - idx) / 8))
                        .frame(width: outbreakContainerSize, height: outbreakContainerSize)

                    // アウトブレイクの駒のアイコン
                    if viewModel.outbreakCount == idx {
                        Image(systemName: "arrowshape.up.fill")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.bottom, outbreakContainerSize * 1/2)
                        Image(systemName: "arrowshape.left.fill")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.trailing, outbreakContainerSize * 1/2)
                        Image(systemName: "arrowshape.right.fill")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.leading, outbreakContainerSize * 1/2)
                        Image(systemName: "arrowshape.down.fill")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.top, outbreakContainerSize * 1/2)
                    }
                }
                .padding(.leading, idx % 2 == 0 ? outbreakContainerSize * (-1.2) : outbreakContainerSize * 1.2)
            }
        }
        .padding()
        .background(Color.gameBoardBackground.opacity(0.6))
    }
}

#Preview {
    OutbreakView()
}
