import Foundation

/**
 solid-name: AccountUsageScanTargets
 solid-category: service
 solid-description: Lists each account's CLI usage directory and Commander usage directory as scan targets.
 */
struct AccountUsageScanTargets: UsageScanTargetProviding {
    func targets(for accounts: [Account]) -> [UsageScanTarget] {
        accounts.flatMap { account in
            [
                UsageScanTarget(directory: account.usageDir, source: .cli, accountID: account.id),
                UsageScanTarget(directory: account.commanderDir, source: .commander, accountID: account.id)
            ]
        }
    }
}
