import SwiftUI

struct PlayerCardFrontView: View {
    @StateObject private var viewModel = PlayerCardFrontViewModel()

    let card: PlayerCard

    var body: some View {
        switch card.type {
        case .city:
            if let city = viewModel.getCity(from: card.id) {
                PlayerCityCardView(city: city)
            }
        case .event:
            if let event = viewModel.getEvent(from: card.id) {
                PlayerEventCardView(event: event)
            }
        case .epidemic:
            PlayerEpidemicCardView()
        }
    }
}

#Preview {
    PlayerEventCardView(event: .airlift)
}
