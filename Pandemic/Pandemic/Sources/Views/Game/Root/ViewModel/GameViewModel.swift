import Combine
import Foundation
import SwiftUI

final class GameViewModel: ObservableObject {
    // MARK: - State

    @Published var shouldDismiss = false
    @Published var alertState: AlertState?
    @Published var showRightPanel = false

    // MARK: - Dependency

    private let deleteGameStateUseCase: DeleteGameStateUseCase
    private let checkGameStatusUseCase: CheckGameStatusUseCase
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    init(
        deleteGameStateUseCase: DeleteGameStateUseCase = DeleteGameStateUseCase(),
        checkGameStatusUseCase: CheckGameStatusUseCase = CheckGameStatusUseCase()
    ) {
        self.deleteGameStateUseCase = deleteGameStateUseCase
        self.checkGameStatusUseCase = checkGameStatusUseCase

        observeNotification()
        checkGameStatus()
    }

    // MARK: - Action

    func closeButtonTapped() {
        alertState = AlertState(
            title: "ゲームを終了しますか？",
            message: "前プレイヤーのターンまでデータが自動保存されています",
            primaryButtonTitle: "ゲームを終了",
            primaryAction: { [weak self] in
                self?.shouldDismiss = true
            },
            primaryRole: .destructive,
            secondaryButtonTitle: "キャンセル"
        )
    }

    func sidebarButtonTapped() {
        showRightPanel.toggle()
    }

    // MARK: - Private

    private func observeNotification() {
        NotificationCenter.default.publisher(for: Notification.Name("GameSet"))
            .receive(on: DispatchQueue.main)
            .sink { [weak self] notification in
                guard let status = notification.userInfo?["status"] as? GameStatus,
                      status != .playing,
                      let reason = notification.userInfo?["reason"] as? String
                        else { return }
                self?.alertState = AlertState(
                    title: status.rawValue,
                    message: reason,
                    primaryButtonTitle: "ゲームを終了",
                    primaryAction: { [weak self] in
                        self?.shouldDismiss = true
                        self?.deleteGameStateUseCase.execute()
                    },
                    primaryRole: .confirm
                )
            }
            .store(in: &cancellables)
    }

    /// すでに終了したゲームが再開されてしまったかを確認
    private func checkGameStatus() {
        checkGameStatusUseCase.execute(context: .onResume)
    }
}
