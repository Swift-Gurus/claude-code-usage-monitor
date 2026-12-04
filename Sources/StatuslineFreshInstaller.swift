import Foundation

/**
 solid-name: StatuslineFreshInstaller
 solid-category: utility
 solid-description: Installs the bundled statusline script and registers it in the settings file of a Claude directory.
 */
struct StatuslineFreshInstaller: StatuslineFreshInstalling {
    private let scriptWriter: StatuslineScriptWriting
    private let settingsRegistrar: StatuslineSettingsRegistering

    init(scriptWriter: StatuslineScriptWriting, settingsRegistrar: StatuslineSettingsRegistering) {
        self.scriptWriter = scriptWriter
        self.settingsRegistrar = settingsRegistrar
    }

    /// Install the full bundled script and configure settings.json
    func installFresh(claudeDir: String) -> Bool {
        let claudeURL = URL(fileURLWithPath: claudeDir)
        let scriptURL = claudeURL.appendingPathComponent("statusline-command.sh")
        let claudeSettingsURL = claudeURL.appendingPathComponent("settings.json")

        guard scriptWriter.writeScript(to: scriptURL, in: claudeURL) else {
            return false
        }
        return settingsRegistrar.register(scriptURL: scriptURL, settingsURL: claudeSettingsURL)
    }
}
