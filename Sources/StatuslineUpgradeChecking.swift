/**
 solid-name: StatuslineUpgradeChecking
 solid-category: abstraction
 solid-description: Contract for checking whether an account's statusline script carries an outdated tracking block.
 */
protocol StatuslineUpgradeChecking {
    func needsUpgrade(claudeDir: String) -> Bool
}
