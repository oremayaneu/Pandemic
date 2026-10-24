import SwiftUI

@main
struct PandemicApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                StartView(viewModel: StartViewModel())
            }
        }
    }
}
