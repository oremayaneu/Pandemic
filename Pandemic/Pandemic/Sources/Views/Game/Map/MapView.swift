import SwiftUI

struct MapView: View {
    @StateObject private var viewModel = MapViewModel()

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size

            Image(.worldMap)
                .resizable()
                .scaledToFit()
                .scaleEffect(viewModel.scale)
                .offset(viewModel.offset)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .contentShape(Rectangle())
                .simultaneousGesture(
                    MagnifyGesture()
                        .onChanged { value in
                            viewModel.updateMagnification(value, containerSize: size)
                        }
                        .onEnded { _ in
                            viewModel.endMagnification()
                        }
                )
                .simultaneousGesture(
                    DragGesture()
                        .onChanged { value in
                            viewModel.updateDrag(value.translation, containerSize: size)
                        }
                        .onEnded { _ in
                            viewModel.endDrag()
                        }
                )
                .onChange(of: geometry.size) { _, _ in
                    viewModel.updateOnSizeChange(size)
                }
        }
        .background(Color.gameBoardBackground)
    }
}

#Preview {
    MapView()
}
