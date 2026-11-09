import SwiftUI

struct DiscardExcessCardSheetView: View {
    var player: Player?
    var cards: [PlayerCard]
    var handler: (String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedCardID: String?

    private let columns = [
        GridItem(.adaptive(minimum: 100), spacing: 10)
    ]

    var body: some View {
        NavigationStack {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(cards) { card in
                    PlayerCardFrontView(card: card)
                        .onTapGesture {
                            selectedCardID = card.id
                        }
                        .confirmationDialog("本当に捨てますか？",
                                            isPresented: Binding(
                                                get: { selectedCardID == card.id },
                                                set: { if !$0 { selectedCardID = nil } }
                                            ),
                                            titleVisibility: .visible
                        ) {
                            Button("捨てる", role: .destructive) {
                                guard let player else { return }
                                handler(player.id, card.id)
                                if cards.count == 8 { dismiss() }
                            }
                            Button("閉じる", role: .close) {}
                        }
                }
            }
            .padding(.horizontal)
            .navigationTitle("\(player?.id ?? "エラー"): カードをあと\(cards.count - 7)枚捨ててください")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.fraction(cards.count <= 5 ? 0.4 : 0.65)])
    }
}
