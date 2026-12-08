import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()
    @Environment(\.dismiss) var dismiss

    @State private var lastOffsetY: CGFloat = 200
    @State private var bottomSheetOffset: CGFloat = 200
    let bottomSheetHeight: CGFloat = 270
    let barSheetHeight: CGFloat = 70

    var body: some View {
        NavigationStack {
            GeometryReader { screenGeometry in
                ZStack(alignment: .bottom) {
                    ZStack(alignment: .center) {
                        MapView()
                            .padding(.bottom, 30)

                        VStack(alignment: .leading, spacing: 0) {
                            // 画面上部コンポーネント
                            GeometryReader { geometry in
                                let isHorizonLayout = geometry.size.width > 1000

                                HStack(alignment: .top, spacing: 20) {
                                    CurrentPlayerView()
                                    Spacer()
                                    VirusCubeRemainingView()
                                    if isHorizonLayout { InfectionRateView() }
                                    VStack(alignment: .center) {
                                        InfectionCardDeckView()
                                        if !isHorizonLayout { InfectionRateView() }
                                    }
                                }
                            }

                            Spacer()

                            // 画面下部コンポーネント
                            HStack(alignment: .bottom, spacing: 20) {
                                OutbreakView()
                                Spacer()
                                CuresDiscoveredView()
                                PlayerCardDeckView()
                                TurnDescriptionView()
                            }
                            .padding(.bottom, barSheetHeight + 5)
                        }
                        .padding(.horizontal)
                    }
                    .background(Color.gameBoardBackground)

                    // BottomSheet
                    ActionBottomSheetView()
                        .frame(height: bottomSheetHeight)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                        .offset(y: bottomSheetOffset)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    let newOffset = lastOffsetY + value.translation.height

                                    bottomSheetOffset = min(
                                        max(newOffset, 0),
                                        bottomSheetHeight - barSheetHeight
                                    )
                                }
                                .onEnded { _ in
                                    lastOffsetY = bottomSheetOffset
                                }
                        )
                }
                .ignoresSafeArea(edges: .bottom)
            }
            .toolbar {
#if os(iOS)
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: {
                        viewModel.closeButtonTapped()
                    }) {
                        Image(systemName: "xmark")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { viewModel.sidebarButtonTapped() }) {
                        Image(systemName: viewModel.showRightPanel ? "chevron.right.2" : "sidebar.squares.right")
                    }
                }
#else
                ToolbarItem(placement: .automatic) {
                    Button(action: {
                        viewModel.closeButtonTapped()
                    }) {
                        Image(systemName: "xmark")
                    }
                }

                ToolbarItem(placement: .automatic) {
                    Button(action: { viewModel.sidebarButtonTapped() }) {
                        Image(systemName: viewModel.showRightPanel ? "chevron.right.2" : "sidebar.squares.right")
                    }
                }
#endif
            }
        }
        .commonAlert($viewModel.alertState)
        .onChange(of: viewModel.shouldDismiss) { _, newValue in
            if newValue {
                dismiss()
            }
        }
        .inspector(isPresented: $viewModel.showRightPanel) {
            GameRightPanelView()
                .presentationDetents([.fraction(0.5), .large])
        }
    }
}


#Preview {
    GameView()
        .preferredColorScheme(nil)
}
