import Foundation

/**
 solid-name: ClaudeDirAccountMatcher
 solid-category: service
 solid-description: Finds the account whose Claude directory equals a given directory after path standardization.
 */
struct ClaudeDirAccountMatcher: AccountMatching {
    private let accounts: [Account]

    init(accounts: [Account]) {
        self.accounts = accounts
    }

    func matchingAccount(claudeDir: String) -> Account? {
        let target = standardized(claudeDir)
        return accounts.first { standardized($0.claudeDir) == target }
    }

    private func standardized(_ path: String) -> String {
        URL(fileURLWithPath: path).standardizedFileURL.path
    }
}
