/**
 solid-name: AccountMatching
 solid-category: abstraction
 solid-description: Contract for finding the account that owns a Claude configuration directory.
 */
protocol AccountMatching {
    func matchingAccount(claudeDir: String) -> Account?
}
