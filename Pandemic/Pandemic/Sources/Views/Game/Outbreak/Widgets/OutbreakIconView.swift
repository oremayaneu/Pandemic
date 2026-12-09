import SwiftUI

struct OutbreakIconView: View {
    let outbreakContainerSize: CGFloat = 30
    var body: some View {
        ZStack(alignment: .center) {
            Rectangle()
                .rotation(Angle(degrees: 45))
                .fill(Color.infectionTheme)
                .frame(width: outbreakContainerSize, height: outbreakContainerSize)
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
}
