/**
 solid-name: SettingsWriting
 solid-category: abstraction
 solid-description: Contract for persisting or removing a setting value under its key.
 */
protocol SettingsWriting {
    func write(_ value: Any, for key: SettingKey)
    func remove(_ key: SettingKey)
}
