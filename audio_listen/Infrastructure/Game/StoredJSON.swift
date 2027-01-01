import Foundation
import os

struct StoredJSON {
    static let unreadableSuffix = ".unreadable"

    private static let logger = Logger(subsystem: "audio_listen", category: "StoredJSON")

    let defaults: UserDefaults

    func read<Value: Decodable>(_ type: Value.Type, forKey key: String) -> Value? {
        guard let data = defaults.data(forKey: key) else { return nil }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            Self.logger.error("Stored \(key) could not be read and was set aside: \(error.localizedDescription)")
            setAside(data, forKey: key)
            return nil
        }
    }

    func write<Value: Encodable>(_ value: Value, forKey key: String) {
        do {
            defaults.set(try JSONEncoder().encode(value), forKey: key)
        } catch {
            Self.logger.error("\(key) could not be saved: \(error.localizedDescription)")
        }
    }

    private func setAside(_ data: Data, forKey key: String) {
        let asideKey = key + Self.unreadableSuffix
        guard defaults.data(forKey: asideKey) == nil else { return }
        defaults.set(data, forKey: asideKey)
    }
}
