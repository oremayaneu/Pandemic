import SwiftUI

struct StartView: View {
    @ObservedObject var viewModel: StartViewModel

    var body: some View {
        TabView(selection: $viewModel.selectedTab) {
            NewGameView(viewModel: viewModel)
                .tabItem {
                    Label("新規", systemImage: "plus.circle.fill")
                }
                .tag(StartViewModel.Tab.new)

            ResumeGameView(viewModel: viewModel)
                .tabItem {
                    Label("再開", systemImage: "arrow.counterclockwise")
                }
                .tag(StartViewModel.Tab.resume)
        }
        .navigationTitle("パンデミック")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: { viewModel.toolButtonTapped() }) {
                    Image(systemName: viewModel.showRoleInfo ? "chevron.right.2" : "questionmark.circle.fill")
                }
            }

        }
        .inspector(isPresented: $viewModel.showRoleInfo) {
            RoleDescriptionsPanel()
                .presentationDetents([.fraction(0.5), .large])
        }
        .fullScreenCover(isPresented: $viewModel.isNavigatingToGame,
                         onDismiss: {
            viewModel.dismissHandler()
        }) {
            GameView()
        }
    }
}

#Preview {
    StartView(viewModel: StartViewModel())
}
