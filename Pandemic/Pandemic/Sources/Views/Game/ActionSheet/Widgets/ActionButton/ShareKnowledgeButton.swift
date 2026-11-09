import SwiftUI

struct ShareKnowledgeButton: View {
    let isDisabled: Bool
    let methodsShareKnowledge: [String: [ActionBottomSheetViewModel.MethodShareKnowledge: [String]]]
    let getCityHandler: (String) -> City?
    let handler: (String, String, ActionBottomSheetViewModel.MethodShareKnowledge) -> Void

    @State var showDialog = false
    @State var showCardSelectDialog = false
    @State var selectedPlayerID: String?
    @State var selectableCityIDs: [String] = []
    @State var selectedMethod: ActionBottomSheetViewModel.MethodShareKnowledge? = nil

    var body: some View {
        Button(action: {
            showDialog = true
        }) {
            Text(PlayerAction.shareKnowledge.rawValue)
                .font(.caption)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isDisabled ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(6)
        }
        .confirmationDialog(PlayerAction.shareKnowledge.rawValue, isPresented: $showDialog, titleVisibility: .visible) {
            if isDisabled {
                Button("閉じる", role: .close) {}
            } else {
                ForEach(methodsShareKnowledge.sorted(by: { $0.key < $1.key }), id: \.key) { playerID, methods in
                    ForEach(methods.sorted(by: { $0.key.rawValue < $1.key.rawValue }), id: \.key) { method, cityIDs in
                        if !cityIDs.isEmpty {
                            Button("\(playerID)\(method == .give ? "に" : "から")\(method.rawValue)") {
                                showCardSelectDialog = true
                                selectedPlayerID = playerID
                                selectableCityIDs = cityIDs
                                selectedMethod = method
                            }
                        }
                    }
                }
            }
        } message: {
            Text(PlayerAction.shareKnowledge.description)
        }
        .confirmationDialog("\(selectedPlayerID ?? "")\(selectedMethod == .give ? "に" : "から")\(selectedMethod?.rawValue ?? "")", isPresented: $showCardSelectDialog, titleVisibility: .visible) {
            ForEach(selectableCityIDs, id: \.self) { cityID in
                if let cityName = getCityHandler(cityID)?.name {
                    Button(cityName) {
                        guard let selectedPlayerID, let selectedMethod else { return }
                        handler(selectedPlayerID, cityID, selectedMethod)
                    }
                }
            }
        }
    }
}
