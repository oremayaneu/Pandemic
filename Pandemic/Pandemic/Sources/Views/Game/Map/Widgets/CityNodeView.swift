import SwiftUI

struct CityNodeView: View {
    let city: City
    let color: Color

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 12, height: 12)
            .overlay {
                Circle()
                    .stroke(.white, lineWidth: 1.5)
            }
            .accessibilityLabel(city.name)
    }
}
