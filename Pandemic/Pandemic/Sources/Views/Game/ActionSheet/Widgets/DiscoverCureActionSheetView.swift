import SwiftUI

struct DiscoverCureActionSheetView: View {
    @ObservedObject var viewModel: ActionBottomSheetViewModel
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.adaptive(minimum: 100), spacing: 10)
    ]

    var selectableCards: [PlayerCard] {
        viewModel.discardableCardForDiscoverCure()
    }

    var body: some View {
        NavigationStack {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(selectableCards) { card in
                    ZStack(alignment: .topTrailing) {
                        PlayerCardFrontView(card: card)
                            .onTapGesture {
                                viewModel.selectDiscardCardForDiscoverCure(id: card.id)
                            }
                        if viewModel.selectedDiscardCardIDsForDiscoverCure.contains(card.id) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.infectionTheme)
                        }
                    }
                }
            }
            .padding(.horizontal)
            // discoverableCureVirusColorButtonTappedにてnilチェックしている
            .navigationTitle("消費する都市カードを選択 \(viewModel.selectedDiscardCardIDsForDiscoverCure.count) / \(viewModel.requiredSameColorCardNum!)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("治療薬を発見") {
                        viewModel.handleDiscoverCure()
                        dismiss()
                    }
                    .disabled(!viewModel.canConfirmDiscoverCure)
                }
            }
        }
        .presentationDetents([.fraction(selectableCards.count <= 5 ? 0.4 : 0.65)])
        .presentationDragIndicator(.visible)
    }
}
