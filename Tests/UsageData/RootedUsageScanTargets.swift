@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: RootedUsageScanTargets
 solid-category: test-fixture
 solid-description: Lists a fixture root and optionally its commander subdirectory as scan targets owned by the first account.
 */
struct RootedUsageScanTargets: UsageScanTargetProviding {
    let root: URL
    let includeCommander: Bool

    func targets(for accounts: [Account]) -> [UsageScanTarget] {
        guard let account = accounts.first else {
            return []
        }
        let cli = UsageScanTarget(directory: root, source: .cli, accountID: account.id)
        let commander = UsageScanTarget(directory: root.appendingPathComponent("commander"), source: .commander, accountID: account.id)
        return includeCommander ? [cli, commander] : [cli]
    }
}
