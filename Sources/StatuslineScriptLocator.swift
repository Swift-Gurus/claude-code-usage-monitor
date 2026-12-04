import Foundation

/**
 solid-name: StatuslineScriptLocator
 solid-category: utility
 solid-description: Resolves the statusline script path from the command stored in a Claude directory's settings file.
 */
struct StatuslineScriptLocator: StatuslineScriptLocating {
    func scriptPath(forClaudeDir claudeDir: String) -> String? {
        let claudeSettingsURL = URL(fileURLWithPath: claudeDir).appendingPathComponent("settings.json")
        guard let data = try? Data(contentsOf: claudeSettingsURL),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let statusLine = json["statusLine"] as? [String: Any],
              let command = statusLine["command"] as? String
        else { return nil }

        let parts = command.split(separator: " ", maxSplits: 10).map(String.init)
        for part in parts.reversed() {
            let expanded = part.hasPrefix("~/") ? NSHomeDirectory() + part.dropFirst() : part
            if expanded.hasSuffix(".sh") {
                return expanded
            }
        }
        return nil
    }
}
