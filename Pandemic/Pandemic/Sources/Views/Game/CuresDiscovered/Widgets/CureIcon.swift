import SwiftUI

struct CureIcon: View {
    let color: Color
    let status: CureStatus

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
                if status == .eradicated {
                    Image(systemName: "nosign")
                        .font(.body)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
        }
        .compositingGroup()
        .opacity(status != .notDiscovered ? 1 : 0.2)
    }
}
