/**
 solid-name: StatuslineInstallationChecking
 solid-category: abstraction
 solid-description: Contract for checking whether the statusline is installed for an account.
 */
protocol StatuslineInstallationChecking {
    func isInstalled(claudeDir: String) -> Bool
}
