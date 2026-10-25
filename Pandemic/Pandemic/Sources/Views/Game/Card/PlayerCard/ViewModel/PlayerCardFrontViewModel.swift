import Combine
import Foundation

final class PlayerCardFrontViewModel: ObservableObject {
    // MARK: - Dependency

    private let mapRepository: MapRepository

    // MARK: - Initialization

    init(
        mapRepository: MapRepository? = nil
    ) {
        self.mapRepository = mapRepository ?? MapRepository()
    }

    // MARK: - Action

    func getCity(from cityId: String) -> City? {
        mapRepository.getAllCities().first { $0.id == cityId }
    }

    func getEvent(from id: String) -> Event? {
        Event.from(id)
    }
}
