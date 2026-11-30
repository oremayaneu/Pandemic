import SwiftUI

extension View {
    func commonAlert(_ item: Binding<AlertState?>) -> some View {
        modifier(CommonAlertModifier(alertState: item))
    }
}

struct CommonAlertModifier: ViewModifier {
    @Binding var alertState: AlertState?

    func body(content: Content) -> some View {
        content.alert(
            alertState?.title ?? "",
            isPresented: Binding(
                get: { alertState != nil },
                set: { if !$0 { alertState = nil } }
            ),
            presenting: alertState
        ) { item in
            if let secondaryTitle = item.secondaryButtonTitle {
                Button(secondaryTitle, role: .cancel) {
                    item.secondaryAction?()
                }
            }
            Button(item.primaryButtonTitle, role: item.primaryRole) {
                item.primaryAction?()
            }
        } message: { item in
            if let message = item.message {
                Text(message)
            }
        }
    }
}
