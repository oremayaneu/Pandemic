import SwiftUI

struct StartView: View {
    @ObservedObject var viewModel: StartViewModel

    var body: some View {
        TabView {
            NewGameView(viewModel: viewModel)
                .tabItem {
                    Label("新規", systemImage: "plus.circle.fill")
                }

            ResumeGameView(viewModel: viewModel)
                .tabItem {
                    Label("再開", systemImage: "arrow.counterclockwise")
                }
        }
        .navigationTitle("パンデミック")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
#if os(iOS)
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: { viewModel.toolButtonTapped() }) {
                    Image(systemName: viewModel.showRoleInfo ? "chevron.right.2" : "questionmark.circle.fill")
                }
            }
#else
            ToolbarItem(placement: .automatic) {
                Button(action: { viewModel.toolButtonTapped() }) {
                    Image(systemName: viewModel.showRoleInfo ? "chevron.right.2" : "questionmark.circle.fill")
                }
            }
#endif
        }
        .inspector(isPresented: $viewModel.showRoleInfo) {
            RoleDescriptionsPanel()
                .presentationDetents([.fraction(0.5), .large])
        }
        .fullScreenCover(isPresented: $viewModel.isNavigatingToGame) {
            GameView()
        }
    }
}

#Preview {
    StartView(viewModel: StartViewModel())
}
