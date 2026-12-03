//
//  DispatcherMoveActionButton.swift
//  Pandemic
//
//  Created by 釆山怜央 on 2026/12/03.
//

import SwiftUI

struct DispatcherMoveActionButton: View {
    let isDisabled: Bool
    let players: [Player]
    let currentCities: [String: City]
    let handler: (String) -> Void

    @State var showDialog = false

    var body: some View {
        Button(action: {
            showDialog = true
        }) {
            Text("特殊移動")
                .font(.caption)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isDisabled ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(6)
        }
        .confirmationDialog("\(PlayerRole.dispatcher.displayName)による特殊移動", isPresented: $showDialog, titleVisibility: .visible) {
            if isDisabled {
                Button("閉じる", role: .close) {}
            } else {
                ForEach(players) { player in
                    if let city = currentCities[player.id] {
                        Button("\(city.name) (\(player.name)の現在地)") {
                            handler(city.id)
                        }
                    }
                }
            }
        } message: {
            Text("1アクションを消費して、いずれかのプレイヤーのコマ1つを、プレイヤーコマがある他の都市へ移動する")
        }
    }
}
