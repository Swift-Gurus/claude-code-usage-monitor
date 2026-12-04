import Foundation

/**
 solid-name: StatuslineInstaller
 solid-category: service
 solid-description: Installs the statusline tracking for an account by upgrading an old block, injecting into a custom script
   or installing the bundled script.
 */
public struct StatuslineInstaller: StatuslineInstalling {
    private let installationChecker: StatuslineInstallationChecking
    private let upgradeChecker: StatuslineUpgradeChecking
    private let scriptLocator: StatuslineScriptLocating
    private let upgrader: StatuslineScriptPatching
    private let injector: StatuslineScriptPatching
    private let freshInstaller: StatuslineFreshInstalling
    private let fileManager: FileManager

    init(
        installationChecker: StatuslineInstallationChecking,
        upgradeChecker: StatuslineUpgradeChecking,
        scriptLocator: StatuslineScriptLocating,
        upgrader: StatuslineScriptPatching,
        injector: StatuslineScriptPatching,
        freshInstaller: StatuslineFreshInstalling,
        fileManager: FileManager
    ) {
        self.installationChecker = installationChecker
        self.upgradeChecker = upgradeChecker
        self.scriptLocator = scriptLocator
        self.upgrader = upgrader
        self.injector = injector
        self.freshInstaller = freshInstaller
        self.fileManager = fileManager
    }

    /// Install statusline for a specific account's .claude directory.
    @discardableResult
    public func install(claudeDir: String) -> Bool {
        guard !installationChecker.isInstalled(claudeDir: claudeDir) else {
            return true
        }

        let usageDir = URL(fileURLWithPath: claudeDir).appendingPathComponent("usage").path
        let existingScript = scriptLocator.scriptPath(forClaudeDir: claudeDir)

        // Check if we need to upgrade an existing script
        if upgradeChecker.needsUpgrade(claudeDir: claudeDir), let path = existingScript {
            return upgrader.patch(scriptAt: path, usageDir: usageDir)
        }

        // Check if there's already a custom script without any tracking
        if let path = existingScript, fileManager.fileExists(atPath: path) {
            return injector.patch(scriptAt: path, usageDir: usageDir)
        }

        // No existing script — install fresh
        return freshInstaller.installFresh(claudeDir: claudeDir)
    }

    /// Install statusline for all configured accounts.
    @discardableResult
    public func installAll(accounts: [Account]) -> Bool {
        var allSuccess = true
        for account in accounts where !installationChecker.isInstalled(claudeDir: account.claudeDir) {
            let success = install(claudeDir: account.claudeDir)
            if !success {
                allSuccess = false
            }
        }
        return allSuccess
    }
}
