import Foundation

class UserDefaultsDataSource<T: Codable> {
    private let userDefaults: UserDefaults
    private let key: String

    init(key: String, userDefaults: UserDefaults = .standard) {
        self.key = key
        self.userDefaults = userDefaults
    }

    func save(_ value: T) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        userDefaults.set(data, forKey: key)
    }

    func load() -> T? {
        guard let data = userDefaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    func delete() {
        userDefaults.removeObject(forKey: key)
    }
}
