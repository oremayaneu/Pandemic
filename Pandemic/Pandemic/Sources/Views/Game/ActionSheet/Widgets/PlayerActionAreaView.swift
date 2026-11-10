import SwiftUI

struct PlayerActionAreaView: View {
    var player: Player
    @ObservedObject var viewModel: ActionBottomSheetViewModel

    var isActionable: Bool {
        player.id == viewModel.currentTurn?.currentPlayerId
        && viewModel.currentTurn?.phase == .action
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
                        Text(viewModel.currentCity(of: player.id)?.name ?? "")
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
                        Text(player.role.displayName).padding(3)
                    }
                    .buttonStyle(.glass)
                    .confirmationDialog(player.role.displayName, isPresented: $viewModel.showsSkillDialog, titleVisibility: .visible) {
                        switch viewModel.currentPlayer?.role {
                        case .dispatcher:
                            Button("閉じる", role: .close) {}
                        case .contingencyPlanner:
                            Button("閉じる", role: .close) {}
                        default:
                            Button("閉じる", role: .close) {}
                        }
                    } message: {
                        Text(player.role.abilityText)
                    }
                }

                HStack(alignment: .top, spacing: 10) {
                    if let playerHand = viewModel.playerHandList?[player.id] {
                        // 手札エリア
                        GeometryReader { geometry in
                            let cardCount = playerHand.count

                            let maxWidth = geometry.size.width
                            let displayableCardCount = Int(maxWidth) / (100 + 8)

                            if cardCount <= displayableCardCount {
                                HStack(spacing: 8) {
                                    ForEach(playerHand) { card in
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
                                        Array(playerHand.enumerated()),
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

                        // アクションエリア
                        VStack(alignment: .leading, spacing: 10) {
                            Text("アクション: \(actionCount)/4")
                                .foregroundColor(.white)
                                .font(.subheadline)
                            HStack(spacing: 10) {
                                /// 駆けつける
                                MoveActionButton(
                                    key: .driveFerry,
                                    isDisabled: !isActionable,
                                    cities: viewModel.adjacentCities(),
                                    handler: { cityID in
                                        viewModel.handleDriveFerry(to: cityID)
                                    }
                                )

                                /// 直行便
                                MoveActionButton(
                                    key: .directFlight,
                                    isDisabled: !isActionable || !viewModel.canDirectFlight(),
                                    cities: viewModel.playerCityCard(of: player.id),
                                    handler: { cityID in
                                        viewModel.handleDirectFlight(to: cityID)
                                    }
                                )

                                /// チャーター便
                                MoveActionButton(
                                    key: .charterFlight,
                                    isDisabled: !isActionable || !viewModel.canCharterFlight(),
                                    cities: viewModel.allCities,
                                    handler: { cityID in
                                        viewModel.handleCharterFlight(to: cityID)
                                    }
                                )
                            }
                            HStack(spacing: 10) {
                                /// シャトル便
                                MoveActionButton(
                                    key: .shuttleFlight,
                                    isDisabled: !isActionable || !viewModel.canShuttleFlight(),
                                    cities: viewModel.flyableResearchStationCities(),
                                    handler: { cityID in
                                        viewModel.handleShuttleFlight(to: cityID)
                                    }
                                )

                                /// 調査基地の設置
                                BuildResearchStationButton(
                                    isDisabled: !isActionable || !viewModel.canBuildResearchStation(),
                                    cities: viewModel.researchStationCities(),
                                    needsRemoveStation: viewModel.needsRemoveResearchStation,
                                    handler: { cityID in
                                        viewModel.handleBuildResearchStation(from: cityID)
                                    }
                                )

                                /// 感染者の治療
                                TreatDiscoverButton(
                                    key: .treatDisease,
                                    isDisabled: !isActionable || !viewModel.canTreatDisease(),
                                    colors: viewModel.removableDisease(),
                                    handler: { virusColor in
                                        viewModel.handleTreatDisease(color: virusColor)
                                    }
                                )
                            }
                            HStack(spacing: 10) {
                                /// 知識の共有
                                ShareKnowledgeButton(
                                    isDisabled: !isActionable || !viewModel.canShareKnowledge(),
                                    methodsShareKnowledge: viewModel.methodsShareKnowledge(),
                                    getCityHandler: { cityID in
                                        viewModel.getCity(from: cityID)
                                    },
                                    handler: { playerID, cityID, method in
                                        viewModel.handleShareKnowledge(targetPlayerID: playerID, cityID: cityID, method: method)
                                    }
                                )

                                /// 治療薬の発見
                                TreatDiscoverButton(
                                    key: .discoverCure,
                                    isDisabled: !isActionable || !viewModel.canDiscoverCure(),
                                    colors: viewModel.discoverableCureVirusColors(),
                                    handler: { virusColor in
                                        viewModel.discoverableCureVirusColorButtonTapped(color: virusColor)
                                    }
                                )

                                /// アクション終了
                                Text("アクション終了")
                                    .foregroundColor(isActionable ? .red : .gray)
                                    .font(.caption)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .onTapGesture {
                                        viewModel.finishActionButtonTapped()
                                    }
                                    .disabled(!isActionable)
                                    .confirmationDialog("アクションの終了", isPresented: $viewModel.showsFinishActionDialog, titleVisibility: .visible) {
                                        Button("終了", role: .destructive) {
                                            viewModel.confirmFinishAction()
                                        }
                                    } message: {
                                        Text("アクションを4回消費せずに終了しますか？")
                                    }
                            }
                        }
                        .frame(width: 300)
                    }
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
                        // TODO: イベントの使用
                    }
                }
                if player.id == viewModel.playerHasExcessCard?.id {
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
