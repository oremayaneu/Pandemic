import SwiftUI

struct PlayerActionAreaView: View {
    var player: Player
    @ObservedObject var viewModel: ActionBottomSheetViewModel

    var isActionPhase: Bool {
        player.id == viewModel.currentTurn?.currentPlayerId
        && viewModel.currentTurn?.phase == .action
    }

    var actionCount: Int {
        guard let currentTurn = viewModel.currentTurn else { return 0 }
        return isActionPhase ? currentTurn.actionCount : 0
    }

    var body: some View {
        GeometryReader { geometry in
            let topInset = geometry.safeAreaInsets.top

            ZStack(alignment: .top) {
                HStack(alignment: .center) {
                    Text("現在地: \(viewModel.currentCity(of: player.id)?.name ?? "")")
                        .foregroundColor(.white)
                        .font(.body)
                    Spacer()
                    Button {
                        viewModel.skillButtonTapped()
                    } label: {
                        Text("スキル").padding(3)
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
                                        PlayerCardFrontView(card: card)
                                    }
                                }
                            } else if cardCount > 1 {   // カード1枚なのに表示が入りきらないパターンを見切る
                                let distance = (maxWidth - 100) / CGFloat(cardCount - 1)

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
                                /// 駆けつける
                                MoveActionButton(
                                    key: .driveFerry,
                                    isDisabled: !isActionPhase,
                                    cities: viewModel.adjacentCities(),
                                    handler: { cityID in
                                        viewModel.handleDriveFerry(to: cityID)
                                    }
                                )

                                /// 直行便
                                MoveActionButton(
                                    key: .directFlight,
                                    isDisabled: !isActionPhase || !viewModel.canDirectFlight(),
                                    cities: viewModel.playerCityCard(of: player.id),
                                    handler: { cityID in
                                        viewModel.handleDirectFlight(to: cityID)
                                    }
                                )

                                /// チャーター便
                                MoveActionButton(
                                    key: .charterFlight,
                                    isDisabled: !isActionPhase || !viewModel.canCharterFlight(),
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
                                    isDisabled: !isActionPhase || !viewModel.canShuttleFlight(),
                                    cities: viewModel.flyableResearchStationCities(),
                                    handler: { cityID in
                                        viewModel.handleShuttleFlight(to: cityID)
                                    }
                                )

                                /// 調査基地の設置
                                BuildResearchStationButton(
                                    isDisabled: !isActionPhase || !viewModel.canBuildResearchStation(),
                                    cities: viewModel.researchStationCities(),
                                    needsRemoveStation: viewModel.needsRemoveResearchStation,
                                    handler: { cityID in
                                        viewModel.handleBuildResearchStation(from: cityID)
                                    }
                                )

                                /// 感染者の治療
                                TreatDiscoverButton(
                                    key: .treatDisease,
                                    isDisabled: !isActionPhase || !viewModel.canTreatDisease(),
                                    colors: viewModel.removableDisease(),
                                    handler: { virusColor in
                                        viewModel.handleTreatDisease(color: virusColor)
                                    }
                                )
                            }
                            HStack(spacing: 10) {
                                /// 知識の共有
                                ShareKnowledgeButton(
                                    isDisabled: !isActionPhase || !viewModel.canShareKnowledge(),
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
                                    isDisabled: !isActionPhase || !viewModel.canDiscoverCure(),
                                    colors: viewModel.discoverableCureVirusColors(),
                                    handler: { virusColor in
                                        viewModel.discoverableCureVirusColorButtonTapped(color: virusColor)
                                    }
                                )

                                /// アクション終了
                                Text("アクション終了")
                                    .foregroundColor(isActionPhase ? .red : .gray)
                                    .font(.caption)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .onTapGesture {
                                        viewModel.finishActionButtonTapped()
                                    }
                                    .disabled(!isActionPhase)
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
            }
            .sheet(isPresented: $viewModel.showsDiscardExcessCardSheet) {
                DiscardExcessCardSheetView(
                    player: viewModel.playerHasExcessCard,
                    cards: viewModel.excessCards(),
                    handler: { playerID, cardID in
                        viewModel.discardPlayerCard(of: playerID, cardID: cardID)
                    }
                )
                .interactiveDismissDisabled(true)
                .presentationBackground(.regularMaterial)   // シート内の要素が白飛びするのを回避
            }
            .ignoresSafeArea(edges: .top)
        }
    }
}
