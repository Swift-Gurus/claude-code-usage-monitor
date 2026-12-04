import Foundation

/**
 solid-name: UsageScanTargetProviding
 solid-category: abstraction
 solid-description: Contract for listing the usage directories to scan for a set of accounts.
 */
protocol UsageScanTargetProviding {
    func targets(for accounts: [Account]) -> [UsageScanTarget]
}
