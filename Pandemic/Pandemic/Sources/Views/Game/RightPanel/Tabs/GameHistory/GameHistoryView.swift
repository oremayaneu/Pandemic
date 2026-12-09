import SwiftUI

struct GameHistoryView: View {
    @StateObject private var viewModel = GameHistoryViewModel()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack {
                if viewModel.gameLogs.count == 0 {
                    Text("履歴はありません")
                        .font(.footnote)
                }
                ForEach(viewModel.gameLogs.reversed()) { log in
                    switch log.group {
                    case .player:
                        HStack(alignment: .bottom) {
                            Text(log.displayDate)
                                .font(.system(size: 10))
                                .foregroundColor(.white)
                            Text(log.message)
                                .font(.footnote)
                                .foregroundColor(.white)
                                .padding(8)
                                .background {
                                    RoundedRectangle(cornerRadius: 10)
                                        .foregroundColor(.gameActionSheetBackground)
                                }
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.leading, 5)
                    case .virus:
                        HStack(alignment: .bottom) {
                            Text(log.message)
                                .font(.footnote)
                                .foregroundColor(.white)
                                .padding(8)
                                .background {
                                    RoundedRectangle(cornerRadius: 10)
                                        .foregroundColor(.infectionBackground)
                                }
                            Text(log.displayDate)
                                .font(.system(size: 10))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.trailing, 5)
                    }
                }
            }
            .padding(.vertical, 5)
        }
    }
}

#Preview {
    GameHistoryView()
}
