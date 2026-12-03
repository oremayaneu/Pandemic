import SwiftUI

struct PlayerActionAreaView: View {
    var player: Player
    @ObservedObject var viewModel: ActionBottomSheetViewModel

    var isActionable: Bool {
        player.id == viewModel.currentPlayer?.id
        && viewModel.playerHasExcessCard == nil // 手札枚数オーバーのプレイヤーがいる場合、イベントカード使用以外のアクション禁止
    }

    var actionCount: Int {
        guard let currentTurn = viewModel.currentTurn else { return 0 }
        return isActionable ? currentTurn.actionCount : 0
    }

    var body: some View {
        GeometryReader { geometry in
            let topInset = geometry.safeAreaInsets.top

            ZStack(alignment: .top) {
                HStack(alignment: .center) {
                    // プレイヤーの現在地表示
                    Label {
                        Text(viewModel.currentCities[player.id]?.name ?? "")
                            .foregroundColor(.white)
                            .font(.caption)
                    } icon: {
                        Image(.playerPiece)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 16)
                            .colorMultiply(player.role.color)
                    }
                    Spacer()
                    // 役職のスキルボタン
                    Button {
                        viewModel.skillButtonTapped()
                    } label: {
                        if let color = viewModel.ExclamationColorForRoleName(player: player) {
                            Label {
                                Text(player.role.displayName)
                                    .foregroundStyle(.primary)
                            } icon: {
                                Image(systemName: "exclamationmark.circle")
                                    .foregroundStyle(color)
                            }
                            .padding(3)
                        } else {
                            Text(player.role.displayName).padding(3)
                        }
                    }
                    .buttonStyle(.glass)
                    .confirmationDialog(player.role.displayName, isPresented: $viewModel.showsSkillDialog, titleVisibility: .visible) {
                        switch (player.role, isActionable) {
                        case (.dispatcher, true):
                            if let controlledPlayerID = viewModel.controlledPlayerID {
                                Button("\(controlledPlayerID)の操作をやめる", role: .destructive) {
                                    viewModel.selectControlledPlayerID(id: nil)
                                }
                            } else {
                                ForEach(viewModel.players ?? []) { player in
                                    if player.id != self.player.id {
                                        Button("\(player.id)を操作する") {
                                            viewModel.selectControlledPlayerID(id: player.id)
                                        }
                                    }
                                }
                            }
                            Button("閉じる", role: .close) {}
                        case (.contingencyPlanner, true):
                            if viewModel.extraCard(of: player.id) == nil {
                                ForEach(viewModel.retrievableEventCards()) { card in
                                    // viewModelで.eventのみを取り出すため、型安全
                                    Button("\(Event.from(card.id)!.title) を回収する") {
                                        viewModel.retrieveEventCard(playerID: player.id, cardID: card.id)
                                    }
                                }
                            }
                            Button("閉じる", role: .close) {}
                        default:
                            Button("閉じる", role: .close) {}
                        }
                    } message: {
                        Text(player.role.abilityText)
                    }
                }

                HStack(alignment: .top, spacing: 10) {
                    // 手札エリア
                    GeometryReader { geometry in
                        let cardCount = viewModel.displayCards(of: player.id).count

                        let maxWidth = geometry.size.width
                        let displayableCardCount = Int(maxWidth) / (100 + 8)

                        if cardCount <= displayableCardCount {
                            HStack(spacing: 8) {
                                ForEach(viewModel.displayCards(of: player.id)) { card in
                                    PlayerActionAreaCardView(
                                        viewModel: viewModel,
                                        player: player,
                                        card: card
                                    )
                                }
                            }
                        } else if cardCount > 1 {   // カード1枚なのに表示が入りきらないパターンを見切る
                            let distance = (maxWidth - 100) / CGFloat(cardCount - 1)

                            ZStack(alignment: .topLeading) {
                                ForEach(
                                    Array(viewModel.displayCards(of: player.id).enumerated()),
                                    id: \.element.id
                                ) { index, card in
                                    PlayerActionAreaCardView(
                                        viewModel: viewModel,
                                        player: player,
                                        card: card
                                    )
                                    .offset(x: CGFloat(index) * distance)
                                }
                            }
                        }

                    }
                    .frame(maxWidth: .infinity)

                    // アクションボタンエリア
                    Group {
                        if viewModel.currentPlayer?.id != player.id {
                            EmptyView()
                        } else if viewModel.currentTurn?.phase == .action {
                            PlayerActionPhaseButtonAreaView(
                                viewModel: viewModel,
                                player: player,
                                isActionable: isActionable,
                                actionCount: actionCount
                            )
                        } else if viewModel.currentTurn?.phase == .cardDraw {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("カードドローフェーズ")
                                    .foregroundColor(.white)
                                    .font(.subheadline)
                                Button() {
                                    guard isActionable else { return }
                                    viewModel.drawPlayerCardButtonTapped()
                                } label: {
                                    Group {
                                        if viewModel.isLoading {
                                            ProgressView()
                                                .tint(.white)
                                        } else {
                                            Label("プレイヤーカードを引く", systemImage: "rectangle.portrait.badge.plus")
                                        }
                                    }
                                    .frame(maxWidth: .infinity, minHeight:50)
                                }
                                .accentColor(Color.white)
                                .background(isActionable ? Color.blue : Color.gray)
                                .cornerRadius(.infinity)
                            }
                        } else if viewModel.currentTurn?.phase == .infection {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("感染フェーズ")
                                    .foregroundColor(.white)
                                    .font(.subheadline)
                                Button() {
                                    guard isActionable else { return }
                                    viewModel.drawInfectionCardButtonTapped()
                                } label: {
                                    Group {
                                        if viewModel.isLoading {
                                            ProgressView()
                                                .tint(.white)
                                        } else {
                                            Label("感染カードを引く", systemImage: "allergens")
                                        }
                                    }
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                }
                                .accentColor(Color.white)
                                .background(isActionable ? Color.infectionTheme : Color.gray)
                                .cornerRadius(.infinity)
                            }
                        }
                    }
                    .frame(width: 300)
                }
                .padding(.top, topInset)
            }
            .padding(.horizontal)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .frame(maxHeight: .infinity)
            .background(Color.gameActionSheetBackground)
            .sheet(isPresented: $viewModel.showsDiscoverCureSheet) {
                DiscoverCureActionSheetView(
                    viewModel: viewModel
                )
                .presentationBackground(.regularMaterial)   // シート内の要素が白飛びするのを回避
            }
            .overlay(
                Group {
                    // 手札オーバープレイヤーの警告
                    if let playerHasExcessCard = viewModel.playerHasExcessCard {
                        ToastView(
                            iconName: "exclamationmark.triangle",
                            message: "\(playerHasExcessCard.id)の手札枚数が超過"
                        )
                    }
                },
                alignment: .top
            )
            .ignoresSafeArea(edges: .top)
        }
    }
}

private struct PlayerActionAreaCardView: View {
    @ObservedObject var viewModel: ActionBottomSheetViewModel
    let player: Player
    let card: PlayerCard

    @State var showDialog = false

    var title: String {
        switch card.type {
        case .city: viewModel.getCity(from: card.id)?.name ?? ""
        case .event: Event.from(card.id)?.title ?? ""
        case .epidemic: ""
        }
    }

    var message: String {
        switch card.type {
        case .event: Event.from(card.id)?.description ?? ""
        default: ""
        }
    }

    var body: some View {
        PlayerCardFrontView(card: card)
            .onTapGesture {
                showDialog = true
            }
            .confirmationDialog(title, isPresented: $showDialog, titleVisibility: .visible) {
                if card.type == .event {
                    Button("使用する", role: .confirm) {
                        // TODO: イベントの使用。extraCardはゲーム外退場
                    }
                }
                // extraCardは捨てられない
                if player.id == viewModel.playerHasExcessCard?.id &&
                    card.id != viewModel.extraCard(of: player.id)?.id {
                    Button("捨てる", role: .destructive) {
                        viewModel.discardPlayerCard(of: player.id, cardID: card.id)
                    }
                }
                Button("閉じる", role: .close) {}
            } message: {
                Text(message)
            }
    }
}
