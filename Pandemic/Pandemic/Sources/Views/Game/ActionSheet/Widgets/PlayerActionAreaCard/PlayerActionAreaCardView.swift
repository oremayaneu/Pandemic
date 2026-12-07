import SwiftUI

struct PlayerActionAreaCardView: View {
    @ObservedObject var viewModel: ActionBottomSheetViewModel
    let player: Player
    let card: PlayerCard
    let isExtraCard: Bool

    var message: String {
        switch card.type {
        case .event: Event.from(card.id)?.description ?? ""
        default: ""
        }
    }

    var body: some View {
        let discardHandler = { viewModel.discardPlayerCard(of: player.id, cardID: card.id) }

        switch card.type {
        case .city:
            if let title = viewModel.getCity(from: card.id)?.name {
                PlayerActionAreaCityCard(
                    card: card,
                    title: title,
                    showDiscardButton: player.id == viewModel.playerHasExcessCard?.id,
                    discardHandler: discardHandler
                )
            }
        case .event:
            if let event = Event.from(card.id) {
                let title = event.title
                let message = event.description
                let showDiscardButton = (player.id == viewModel.playerHasExcessCard?.id &&
                                         card.id != viewModel.extraCard(of: player.id)?.id)

                switch event {
                case .airlift:
                    PlayerActionAreaAirliftCard(
                        card: card,
                        title: title,
                        message: message,
                        showDiscardButton: showDiscardButton,
                        discardHandler: discardHandler,
                        completionHandler: { playerID, cityID in
                            viewModel.handleAirlift(movedPlayerID: playerID, to: cityID, cardHolderID: player.id, isExtraCard: isExtraCard)
                        },
                        players: viewModel.players ?? [],
                        cities: viewModel.allCities
                    )
                case .governmentGrant:
                    let cities = viewModel.allCities
                    let buildedCities = viewModel.researchStationCities()
                    let buildableCities = cities.filter({
                        !buildedCities.map({ $0.id }).contains($0.id)
                    })
                    PlayerActionAreaGovernmentGrantCard(
                        card: card,
                        title: title,
                        message: message,
                        showDiscardButton: showDiscardButton,
                        discardHandler: discardHandler,
                        completionHandler: { buildCityID, removeCityID in
                            viewModel.handleGovernmentGrant(buildCityID: buildCityID, removeCityID: removeCityID, cardHolderID: player.id, isExtraCard: isExtraCard)
                        },
                        buildableCities: buildableCities,
                        buildedCities: buildedCities,
                        needsRemoveResearchStation: viewModel.needsRemoveResearchStation
                    )
                case .forecast:
                    PlayerActionAreaForecastCard(
                        card: card,
                        title: title,
                        message: message,
                        showDiscardButton: showDiscardButton,
                        discardHandler: discardHandler,
                        completionHandler: { topCards in
                            viewModel.handleForecast(topInfectionCards: topCards, cardHolderID: player.id, isExtraCard: isExtraCard)
                        },
                        topCityCards: viewModel.forecastTopCities()
                    )
                case .resilientPopulation:
                    PlayerActionAreaResilientPopulationCard(
                        card: card,
                        title: title,
                        message: message,
                        showDiscardButton: showDiscardButton,
                        discardHandler: discardHandler,
                        completionHandler: { removeCityID in
                            viewModel.handleResilientPopulation(removeCityID: removeCityID, cardHolderID: player.id, isExtraCard: isExtraCard)
                        },
                        removableCities: viewModel.removableCityFromDiscardPile()
                    )
                case .oneQuietNight:
                    PlayerActionAreaOneQuietNightCard(
                        card: card,
                        title: title,
                        message: message,
                        showDiscardButton: showDiscardButton,
                        discardHandler: discardHandler,
                        completionHandler: {
                            viewModel.handleOneQuietNight(cardHolderID: player.id, isExtraCard: isExtraCard)
                        }
                    )
                }
            }
        case .epidemic:
            EmptyView()
        }
    }
}
