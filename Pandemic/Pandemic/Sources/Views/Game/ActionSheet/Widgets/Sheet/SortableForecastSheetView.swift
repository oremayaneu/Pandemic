import SwiftUI

struct SortableForecastSheetView: View {
    let completionHandler: ([City]) -> Void

    @State var topCityCards: [City]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack {
            HStack(alignment: .center) {
                Button(action: {
                    // TODO: 予測の処理を完了しないままシートを閉じた際、予測以外の操作を不可能にしたい
                    dismiss()
                }) {
                    Text("閉じる").padding(3)
                }
                .buttonStyle(.glass)
                Spacer()
                Text("感染カードの上から6枚の順番を変更")
                Spacer()
                Button(action: {
                    completionHandler(topCityCards)
                    dismiss()
                }) {
                    Text("決定").padding(3)
                }
                .buttonStyle(.glass)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 15)

            List {
                ForEach(topCityCards) { city in
                    Label {
                        Text(city.name)
                            .foregroundColor(.primary)
                    } icon: {
                        Image(city.color.cubeImage)
                            .resizable()
                            .frame(width: 20, height: 20)
                    }
                }
                .onMove { source, destination in
                    topCityCards.move(
                        fromOffsets: source,
                        toOffset: destination
                    )
                }
            }
            .scrollContentBackground(.hidden)
#if os(iOS)
            .environment(\.editMode, .constant(.active))
#endif

            Text("※シートを閉じてゲーム盤面を確認できますが、予測の処理を完了するまで他操作は不可能です")
                .foregroundColor(.white)
                .font(.caption)
        }
        .padding(.vertical, 15)
        .background(Color.black)
        .interactiveDismissDisabled()
        .presentationDetents([.fraction(0.75)])
    }
}
