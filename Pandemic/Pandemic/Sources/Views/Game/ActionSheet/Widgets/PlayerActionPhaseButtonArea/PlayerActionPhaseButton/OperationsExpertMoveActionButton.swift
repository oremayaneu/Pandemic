//
//  OperationsExpertMoveActionButton.swift
//  Pandemic
//
//  Created by 釆山怜央 on 2026/12/03.
//

import SwiftUI

struct OperationsExpertMoveActionButton: View {
    let isDisabled: Bool
    let playerCardCities: [City]
    let cities: [City]
    let handler: (String, String) -> Void

    @State var showDiscardDialog = false
    @State var showMoveDialog = false
    @State var selectedCardID: String?

    var body: some View {
        Button(action: {
            showDiscardDialog = true
        }) {
            Text("特殊移動")
                .font(.caption)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isDisabled ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(6)
        }
        .confirmationDialog("\(PlayerRole.operationsExpert.displayName)による特殊移動", isPresented: $showDiscardDialog, titleVisibility: .visible) {
            if isDisabled {
                Button("閉じる", role: .close) {}
            } else {
                ForEach(playerCardCities) { city in
                    Button(city.name) {
                        selectedCardID = city.id
                        showDiscardDialog = false
                        showMoveDialog = true
                    }
                }
            }
        } message: {
            Text("各ターンに1度、1アクションを消費して、いずれかの都市カード1枚を捨て札にすることで、調査基地のある都市から好きな都市へ移動する\n\n捨てる都市カードを選択。（この時点でまだ捨てられません）")
        }
        .confirmationDialog("\(PlayerRole.operationsExpert.displayName)による特殊移動", isPresented: $showMoveDialog, titleVisibility: .visible) {
            if isDisabled {
                Button("閉じる", role: .close) {}
            } else {
                ForEach(cities) { city in
                    Button(city.name) {
                        guard let selectedCardID else { return }
                        handler(selectedCardID, city.id)
                    }
                }
            }
        } message: {
            Text("各ターンに1度、1アクションを消費して、いずれかの都市カード1枚を捨て札にすることで、調査基地のある都市から好きな都市へ移動する\n\n移動する都市を選択。")
        }
    }
}
