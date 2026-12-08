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
        VStack {
            HStack {
                Button(action: {
                    dismiss()
                }) {
                    Text("キャンセル").padding(3)
                }
                .buttonStyle(.glass)
                Spacer()
                Text("消費する都市カードを選択 \(selectedCardIDs.count) / \(requiredSameColorCardNum)")
                Spacer()
                Button(action: {
                    completionHandler(selectedCardIDs)
                    dismiss()
                }) {
                    Text("治療薬を発見").padding(3)
                }
                .disabled(selectedCardIDs.count != requiredSameColorCardNum)
                .buttonStyle(.glass)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 15)

            Spacer()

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
            .scrollContentBackground(.hidden)
            .padding(.horizontal)
        }
        .padding(.vertical, 15)
        .background(Color.black)
        .interactiveDismissDisabled()
        .presentationDetents([.fraction(selectableCards.count <= 5 ? 0.4 : 0.65)])
    }
}
