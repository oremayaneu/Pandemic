import SwiftUI

struct GameHelpContainerView: View {

    var title: String
    var subtitle: String
    var iconName: String
    var description: String
    var infoMessage: String?

    @State private var isExpanded = false

    var body: some View {
        HStack(alignment: .top) {
            Image(systemName: iconName)
                .foregroundStyle(.white)
                .padding(.top, 9)
                .frame(width: 20)

            VStack {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.subheadline)
                            .foregroundColor(.white)

                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundStyle(.white)
                }

                if isExpanded {
                    Text(description)
                        .foregroundColor(.white)
                        .font(.footnote)
                        .padding(.top, 8)

                    if let infoMessage {
                        HStack(alignment: .top) {
                            Image(systemName: "info.circle")
                            Text(infoMessage)
                        }
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(8)
                        .background {
                            RoundedRectangle(cornerRadius: 10)
                                .foregroundColor(.gameActionSheetBackground)
                        }
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .stroke(
                    isExpanded ? .white : .gray,
                    lineWidth: 2
                )
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                isExpanded.toggle()
            }
        }
    }
}
