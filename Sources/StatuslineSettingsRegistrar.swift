import Foundation

/**
 solid-name: StatuslineSettingsRegistrar
 solid-category: utility
 solid-description: Writes the statusLine command into a settings JSON file while keeping every other existing setting.
 */
struct StatuslineSettingsRegistrar: StatuslineSettingsRegistering {
    private let fileManager: FileManager

    init(fileManager: FileManager) {
        self.fileManager = fileManager
    }

    func register(scriptURL: URL, settingsURL claudeSettingsURL: URL) -> Bool {
        do {
            var json: [String: Any] = [:]
            if fileManager.fileExists(atPath: claudeSettingsURL.path),
               let data = try? Data(contentsOf: claudeSettingsURL),
               let existing = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                json = existing
            }

            json["statusLine"] = [
                "type": "command",
                "command": "sh \(scriptURL.path)"
            ] as [String: String]

            let data = try JSONSerialization.data(
                withJSONObject: json, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
            )
            try data.write(to: claudeSettingsURL, options: .atomic)
            return true
        } catch {
            print("Failed to update settings.json: \(error)")
            return false
        }
    }
}
