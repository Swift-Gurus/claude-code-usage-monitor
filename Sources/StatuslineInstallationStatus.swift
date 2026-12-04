import Foundation

/**
 solid-name: StatuslineInstallationStatus
 solid-category: utility
 solid-description: Reads an account's statusline script to tell whether the current tracking block is installed or an older one needs replacing.
 */
struct StatuslineInstallationStatus: StatuslineInstallationChecking, StatuslineUpgradeChecking {
    private let locator: StatuslineScriptLocating
    private let markers: StatuslineMarkers

    init(locator: StatuslineScriptLocating, markers: StatuslineMarkers) {
        self.locator = locator
        self.markers = markers
    }

    /// Check if statusline is installed for a specific account with current snippet version.
    func isInstalled(claudeDir: String) -> Bool {
        guard let content = scriptContent(claudeDir: claudeDir) else {
            return false
        }
        return content.contains(markers.tracking)
    }

    /// True when an older tracking version exists and needs replacing.
    func needsUpgrade(claudeDir: String) -> Bool {
        guard let content = scriptContent(claudeDir: claudeDir) else {
            return false
        }
        // Has old marker but not current version marker
        return content.contains(markers.legacy) && !content.contains(markers.tracking)
    }

    private func scriptContent(claudeDir: String) -> String? {
        guard let scriptPath = locator.scriptPath(forClaudeDir: claudeDir) else {
            return nil
        }
        return try? String(contentsOfFile: scriptPath, encoding: .utf8)
    }
}
