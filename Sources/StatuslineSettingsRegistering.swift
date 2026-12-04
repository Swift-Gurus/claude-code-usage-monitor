import Foundation

/**
 solid-name: StatuslineSettingsRegistering
 solid-category: abstraction
 solid-description: Contract for registering a statusline script command in a Claude directory's settings file.
 */
protocol StatuslineSettingsRegistering {
    func register(scriptURL: URL, settingsURL: URL) -> Bool
}
