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
                            Button("キャンセル", role: .cancel) {}
                        case .contingencyPlanner:
                            
                            Button("キャンセル", role: .cancel) {}
                        default:
                            Button("キャンセル", role: .cancel) {}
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
                                Menu {
                                    ForEach(viewModel.adjacentCities()) { city in
                                        Button(city.name) {
                                            viewModel.handleDriveFerry(to: city.id)
                                        }
                                    }
                                } label: {
                                    ActionButtonLabel(title: PlayerAction.driveFerry.rawValue, isDisabled: !isActionPhase)
                                }
                                .disabled(!isActionPhase)

                                /// 直行便
                                Menu {
                                    ForEach(viewModel.playerCityCard(of: player.id)) { city in
                                        Button(city.name) {
                                            viewModel.handleDirectFlight(to: city.id)
                                        }
                                    }
                                } label: {
                                    ActionButtonLabel(title: PlayerAction.directFlight.rawValue, isDisabled: !isActionPhase || !viewModel.canDirectFlight())
                                }
                                .disabled(!isActionPhase || !viewModel.canDirectFlight())

                                /// チャーター便
                                Menu {
                                    ForEach(viewModel.allCities) { city in
                                        Button(city.name) {
                                            viewModel.handleCharterFlight(to: city.id)
                                        }
                                    }
                                } label: {
                                    ActionButtonLabel(title: PlayerAction.charterFlight.rawValue, isDisabled: !isActionPhase || !viewModel.canCharterFlight())
                                }
                                .disabled(!isActionPhase || !viewModel.canCharterFlight())
                            }
                            HStack(spacing: 10) {
                                /// シャトル便
                                Menu {
                                    ForEach(viewModel.flyableResearchStationCities()) { city in
                                        Button(city.name) {
                                            viewModel.handleShuttleFlight(to: city.id)
                                        }
                                    }
                                } label: {
                                    ActionButtonLabel(title: PlayerAction.shuttleFlight.rawValue, isDisabled: !isActionPhase || !viewModel.canShuttleFlight())
                                }
                                .disabled(!isActionPhase || !viewModel.canShuttleFlight())

                                /// 調査基地の設置
                                ActionButtonLabel(title: PlayerAction.buildResearchStation.rawValue, isDisabled: !isActionPhase || !viewModel.canBuildResearchStation())
                                    .onTapGesture {
                                        viewModel.buildResearchStationTapped()
                                    }
                                    .disabled(!isActionPhase || !viewModel.canBuildResearchStation())
                                    .confirmationDialog("調査基地を取り除く都市を選択", isPresented: $viewModel.showsRemoveResearchStationDialog, titleVisibility: .visible) {
                                        ForEach(viewModel.researchStationCities()) { city in
                                            Button(city.name) {
                                                viewModel.removeResearchStationCityTapped(from: city.id)
                                            }
                                        }
                                    } message: {
                                        Text("基地の設置は6個までです。1つ取り除いてください。")
                                    }

                                /// 感染者の治療
                                Menu {
                                    ForEach(viewModel.removableDisease(), id: \.self) { virusColor in
                                        Button(action: {
                                            viewModel.handleTreatDisease(color: virusColor)
                                        }) {
                                            HStack {
                                                Image(virusColor.cubeImage)
                                                Text(virusColor.rawValue)
                                            }
                                        }
                                    }
                                } label: {
                                    ActionButtonLabel(title: PlayerAction.treatDisease.rawValue, isDisabled: !isActionPhase || !viewModel.canTreatDisease())
                                }
                                .disabled(!isActionPhase || !viewModel.canTreatDisease())
                            }
                            HStack(spacing: 10) {
                                /// 知識の共有
                                Menu {
                                    ForEach(viewModel.methodsShareKnowledge().sorted(by: { $0.key < $1.key }), id: \.key) { playerID, methods in
                                        ForEach(methods.sorted(by: { $0.key.rawValue < $1.key.rawValue }), id: \.key) { method, cityIDs in
                                            Menu("\(playerID)\(method == .give ? "に" : "から")\(method.rawValue)") {
                                                ForEach(cityIDs, id: \.self) { cityID in
                                                    if let cityName = viewModel.getCity(from: cityID)?.name {
                                                        Button(cityName) {
                                                            viewModel.handleShareKnowledge(targetPlayerID: playerID, cityID: cityID, method: method)
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                } label: {
                                    ActionButtonLabel(title: PlayerAction.shareKnowledge.rawValue, isDisabled: !isActionPhase || !viewModel.canShareKnowledge())
                                }
                                .disabled(!isActionPhase || !viewModel.canShareKnowledge())

                                /// 治療薬の発見
                                Menu {
                                    ForEach(viewModel.discoverableCureVirusColors(), id: \.self) { virusColor in
                                        Button(action: {
                                            viewModel.discoverableCureVirusColorButtonTapped(color: virusColor)
                                        }) {
                                            HStack {
                                                Image(virusColor.cubeImage)
                                                Text(virusColor.rawValue)
                                            }
                                        }
                                    }
                                } label: {
                                    ActionButtonLabel(title: PlayerAction.discoverCure.rawValue, isDisabled: !isActionPhase || !viewModel.canDiscoverCure())
                                }
                                .disabled(!isActionPhase || !viewModel.canDiscoverCure())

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
            .padding()
            .frame(maxWidth: .infinity)
            .frame(maxHeight: .infinity)
            .background(Color.gameActionSheetBackground)
            .sheet(isPresented: $viewModel.showsDiscoverCureSheet) {
                DiscoverCureActionSheetView(
                    viewModel: viewModel
                )
            }
            .ignoresSafeArea(edges: .top)
        }
    }
}

struct ActionButtonLabel: View {

    let title: String
    var isDisabled = false

    var body: some View {
        Text(title)
            .font(.caption)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isDisabled ? Color.gray : Color.blue)
            .foregroundColor(.white)
            .cornerRadius(6)
    }
}

#Preview {
    PlayerActionAreaView(
        player: Player(id: "Player1", role: .contingencyPlanner),
        viewModel: ActionBottomSheetViewModel()
    )
}
