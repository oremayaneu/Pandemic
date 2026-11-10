import SwiftUI

struct ToastView: View {
    var iconName: String?
    let message: String

    var body: some View {
        HStack {
            if let iconName {
                Image(systemName: iconName)
            }
            Text(message)
                .font(.subheadline)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.8))
        .cornerRadius(8)
        .padding(.top, 50)
        .transition(.move(edge: .top).combined(with: .opacity))
        .animation(.easeInOut(duration: 0.3), value: message)
    }
}
