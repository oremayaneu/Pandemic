import SwiftUI

struct CureIcon: View {
    let color: Color
    let isCured: Bool

    var body: some View {

        VStack(spacing: -5) {
            Image(systemName: "triangle.fill")
                .resizable()
                .frame(width: 18, height: 10)
                .foregroundColor(color)
                .rotationEffect(Angle(degrees: 180))
            ZStack(alignment: .center) {
                Image(systemName: "rectangle.portrait.fill")
                    .resizable()
                    .frame(width: 20, height: 30)
                    .foregroundColor(color)
                if isCured {
                    Image(systemName: "nosign")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
        }
    }
}
