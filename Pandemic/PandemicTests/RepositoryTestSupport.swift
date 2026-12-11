import Foundation
@testable import Pandemic

/// テストごとに隔離された UserDefaults を使う DataSource を作る
func makeTestDataSource<T: Codable>(key: String = "test") -> UserDefaultsDataSource<T> {
    let suiteName = "test.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    return UserDefaultsDataSource(key: key, userDefaults: defaults)
}
