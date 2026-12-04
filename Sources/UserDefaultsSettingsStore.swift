import Foundation

/**
 solid-name: UserDefaultsSettingsStore
 solid-category: utility
 solid-description: Reads and writes setting values in a UserDefaults suite under the stored setting keys.
 */
struct UserDefaultsSettingsStore: SettingsReading, SettingsWriting {
    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    func string(for key: SettingKey) -> String? {
        defaults.string(forKey: key.rawValue)
    }

    func integer(for key: SettingKey) -> Int {
        defaults.integer(forKey: key.rawValue)
    }

    func object(for key: SettingKey) -> Any? {
        defaults.object(forKey: key.rawValue)
    }

    func write(_ value: Any, for key: SettingKey) {
        defaults.set(value, forKey: key.rawValue)
    }

    func remove(_ key: SettingKey) {
        defaults.removeObject(forKey: key.rawValue)
    }
}
