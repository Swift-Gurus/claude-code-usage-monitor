/**
 solid-name: SettingsReading
 solid-category: abstraction
 solid-description: Contract for reading persisted setting values as strings, integers or raw objects.
 */
protocol SettingsReading {
    func string(for key: SettingKey) -> String?
    func integer(for key: SettingKey) -> Int
    func object(for key: SettingKey) -> Any?
}
