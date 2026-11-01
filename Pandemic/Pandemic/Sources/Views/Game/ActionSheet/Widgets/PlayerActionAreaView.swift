import SwiftUI

struct PlayerActionAreaView: View {
    var player: Player
    @State var playerHand: [PlayerCard]
    @State var currentTurn: CurrentTurn
    var adjacentCities: [City]
    var actionHandler: (PlayerAction, String?, String?) -> Void
    var finishActionHandler: () -> Void

    var isCurrentPlayer: Bool {
        player.id == currentTurn.currentPlayerId
    }

    var actionCount: Int {
        isCurrentPlayer ? currentTurn.actionCount : 0
    }

    var body: some View {
        HStack(alignment: .top) {
            // 手札エリア
            GeometryReader { geometry in
                let cardCount = playerHand.count

                let screenWidth = geometry.size.width
                let displayableAreaWidth = screenWidth - 20 * 2 - 10
                let displayableCardCount = Int(displayableAreaWidth) / (100 + 8)

                if cardCount <= displayableCardCount {
                    HStack(spacing: 8) {
                        ForEach(playerHand) { card in
                            PlayerCardFrontView(card: card)
                        }
                    }
                } else if cardCount > 1 {   // カード1枚なのに表示が入りきらないパターンを見切る
                    let distance = (displayableAreaWidth - 100) / CGFloat(cardCount - 1)

                    ZStack(alignment: .topLeading) {
                        ForEach(
                            Array(playerHand.enumerated()),
                            id: \.element.id
                        ) { index, card in
                            PlayerCardFrontView(card: card)
                                .offset(x: CGFloat(index) * distance)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)

            // アクションエリア
            VStack(alignment: .leading, spacing: 10) {
                Text("アクション: \(actionCount)/4")
                    .foregroundColor(.white)
                    .font(.subheadline)
                HStack(spacing: 10) {
                    Menu {
                        ForEach(adjacentCities) { city in
                            Button(city.name) {
                                actionHandler(.driveFerry, currentTurn.currentPlayerId, city.id)
                            }
                        }
                    } label: {
                        ActionButton(title: "駆けつける", action: {  }, isDisabled: !isCurrentPlayer)
                    }
                    .disabled(!isCurrentPlayer)
                    ActionButton(title: "直行便", action: { actionHandler(.directFlight, nil, nil) }, isDisabled: !isCurrentPlayer)
                    ActionButton(title: "シャトル", action: { actionHandler(.shuttleFlight, nil, nil) }, isDisabled: !isCurrentPlayer)
                }
                HStack(spacing: 10) {
                    ActionButton(title: "チャーター", action: { actionHandler(.charterFlight, nil, nil) }, isDisabled: !isCurrentPlayer)
                    ActionButton(title: "研究施設", action: { actionHandler(.buildResearchStation, nil, nil) }, isDisabled: !isCurrentPlayer)
                    ActionButton(title: "治療", action: { actionHandler(.treatDisease, nil, nil) }, isDisabled: !isCurrentPlayer)
                }
                HStack(spacing: 10) {
                    ActionButton(title: "知識共有", action: { actionHandler(.shareKnowledge, nil, nil) }, isDisabled: !isCurrentPlayer)
                    ActionButton(title: "治療薬", action: { actionHandler(.discoverCure, nil, nil) }, isDisabled: !isCurrentPlayer)
                    Button(action: { finishActionHandler() }) {
                        Text("アクション終了")
                            .foregroundColor(isCurrentPlayer ? .red : .gray)
                            .font(.caption)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .disabled(!isCurrentPlayer)
                }
            }
            .frame(width: 300)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .frame(maxHeight: .infinity)
        .background(Color.gameActionSheetBackground)
    }
}

struct ActionButton: View {
    let title: String
    let action: () -> Void
    @State var isDisabled = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isDisabled ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(6)
        }
        .disabled(isDisabled)
    }
}

#Preview {
    PlayerActionAreaView(
        player: Player(id: "Player1", role: .contingencyPlanner),
        playerHand: [PlayerCard(id: "tokyo")],
        currentTurn: CurrentTurn(currentPlayerId: "Player1", phase: .action, actionCount: 1),
        adjacentCities: [],
        actionHandler: { _, _, _ in },
        finishActionHandler: {}
    )
}
