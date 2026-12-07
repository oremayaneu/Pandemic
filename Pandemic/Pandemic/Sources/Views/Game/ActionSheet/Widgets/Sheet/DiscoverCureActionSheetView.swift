import SwiftUI

struct DiscoverCureActionSheetView: View {
    var selectableCards: [PlayerCard]
    var requiredSameColorCardNum: Int
    var completionHandler: ([String]) -> Void

    @State private var selectedCardIDs: [String] = []

    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.adaptive(minimum: 100), spacing: 10)
    ]

    var body: some View {
        NavigationStack {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(selectableCards) { card in
                    ZStack(alignment: .topTrailing) {
                        PlayerCardFrontView(card: card)
                            .onTapGesture {
                                if selectedCardIDs.contains(card.id) {
                                    selectedCardIDs.removeAll(where: {
                                        $0 == card.id
                                    })
                                } else {
                                    selectedCardIDs += [card.id]
                                }
                            }
                        if selectedCardIDs.contains(card.id) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.infectionTheme)
                        }
                    }
                }
            }
            .padding(.horizontal)
            .navigationTitle("消費する都市カードを選択 \(selectedCardIDs.count) / \(requiredSameColorCardNum)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("治療薬を発見") {
                        completionHandler(selectedCardIDs)
                        dismiss()
                    }
                    .disabled(selectedCardIDs.count != requiredSameColorCardNum)
                }
            }
        }
        .presentationDetents([.fraction(selectableCards.count <= 5 ? 0.4 : 0.65)])
        .presentationDragIndicator(.visible)
    }
}
