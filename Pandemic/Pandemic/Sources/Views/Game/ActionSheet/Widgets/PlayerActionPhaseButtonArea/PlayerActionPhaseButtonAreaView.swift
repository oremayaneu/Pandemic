import SwiftUI

struct PlayerActionPhaseButtonAreaView: View {
    @ObservedObject var viewModel: ActionBottomSheetViewModel
    let player: Player
    let isActionable: Bool
    let actionCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("アクションフェーズ: \(actionCount)/4")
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
    }
}
