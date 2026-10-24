import SwiftUI

struct NewGameView: View {
    @ObservedObject var viewModel: StartViewModel

    var body: some View {
        VStack(spacing: 40) {
            ScrollView {
                VStack(spacing: 30) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("プレイヤー数")
                            .font(.headline)
                        HStack(spacing: 15) {
                            ForEach(2...4, id: \.self) { num in
                                Button(action: { viewModel.selectPlayerCount(num) }) {
                                    Text("\(num)人")
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(viewModel.selectedPlayerCount == num ? Color.blue : Color.gray.opacity(0.3))
                                        .foregroundColor(viewModel.selectedPlayerCount == num ? .white : .black)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("難易度")
                            .font(.headline)
                        VStack(spacing: 10) {
                            Button(action: { viewModel.selectDifficulty(.beginner) }) {
                                HStack {
                                    Text("入門")
                                    Spacer()
                                    Text("エピデミック4枚")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(viewModel.selectedDifficulty == .beginner ? Color.green : Color.gray.opacity(0.3))
                                .foregroundColor(viewModel.selectedDifficulty == .beginner ? .white : .black)
                                .cornerRadius(8)
                            }

                            Button(action: { viewModel.selectDifficulty(.standard) }) {
                                HStack {
                                    Text("標準")
                                    Spacer()
                                    Text("エピデミック5枚")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(viewModel.selectedDifficulty == .standard ? Color.orange : Color.gray.opacity(0.3))
                                .foregroundColor(viewModel.selectedDifficulty == .standard ? .white : .black)
                                .cornerRadius(8)
                            }

                            Button(action: { viewModel.selectDifficulty(.heroic) }) {
                                HStack {
                                    Text("英雄的")
                                    Spacer()
                                    Text("エピデミック6枚")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(viewModel.selectedDifficulty == .heroic ? Color.red : Color.gray.opacity(0.3))
                                .foregroundColor(viewModel.selectedDifficulty == .heroic ? .white : .black)
                                .cornerRadius(8)
                            }
                        }
                    }

                    if !viewModel.selectedRoles.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("役職選択")
                                    .font(.headline)
                                Spacer()
                                Button(action: { viewModel.randomizeRolesButtonTapped() }) {
                                    Text("ランダム")
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.blue)
                                        .foregroundColor(.white)
                                        .cornerRadius(4)
                                }
                            }

                            ForEach(0..<viewModel.selectedRoles.count, id: \.self) { playerIndex in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("プレイヤー \(playerIndex + 1)")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)

                                    Picker("役職", selection: Binding(
                                        get: {
                                            playerIndex < viewModel.selectedRoles.count
                                                ? viewModel.selectedRoles[playerIndex]
                                                : PlayerRole.scientist
                                        },
                                        set: { viewModel.selectRole(for: playerIndex, role: $0) }
                                    )) {
                                        ForEach(PlayerRole.allCases, id: \.self) { role in
                                            Text(role.displayName).tag(role)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .padding()
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(8)
                            }
                        }
                    }
                }
                .padding()
            }
            .frame(maxHeight: .infinity)

            Button(action: {
                viewModel.startGameButtonTapped()
            }) {
                Text("ゲームを開始")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.isReadyToStart ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .disabled(!viewModel.isReadyToStart)
            .fullScreenCover(isPresented: $viewModel.isNavigatingToGame) {
                GameView()
            }
        }
        .padding()
        .foregroundColor(.white)
        .background(Color.gameBoardBackground)
    }
}

#Preview {
    NewGameView(viewModel: StartViewModel())
}
