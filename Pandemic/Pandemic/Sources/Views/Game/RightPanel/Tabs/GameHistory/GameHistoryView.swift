import SwiftUI

struct GameHistoryView: View {
    @StateObject private var viewModel = GameHistoryViewModel()

    var body: some View {
        VStack {
            TextField("履歴を検索", text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 5)
            ScrollView(showsIndicators: false) {
                VStack {
                    if viewModel.filteredLogs.count == 0 {
                        Text(viewModel.searchText.isEmpty ? "履歴はありません" : "該当する履歴はありません")
                            .font(.footnote)
                    }
                    ForEach(viewModel.filteredLogs.reversed()) { log in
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
}

#Preview {
    GameHistoryView()
}
