import SwiftUI

struct AlertState: Identifiable {
    let id = UUID()
    let title: String
    let message: String?
    let primaryButtonTitle: String
    let primaryAction: (() -> Void)?
    let primaryRole: ButtonRole?
    let secondaryButtonTitle: String?
    let secondaryAction: (() -> Void)?

    init(
        title: String,
        message: String? = nil,
        primaryButtonTitle: String = "OK",
        primaryAction: (() -> Void)? = nil,
        primaryRole: ButtonRole? = nil,
        secondaryButtonTitle: String? = nil,
        secondaryAction: (() -> Void)? = nil
    ) {
        self.title = title
        self.message = message
        self.primaryButtonTitle = primaryButtonTitle
        self.primaryAction = primaryAction
        self.primaryRole = primaryRole
        self.secondaryButtonTitle = secondaryButtonTitle
        self.secondaryAction = secondaryAction
    }
}

