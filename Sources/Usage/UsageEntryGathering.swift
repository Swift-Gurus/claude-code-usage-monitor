import Foundation

/**
 solid-name: UsageEntryGathering
 solid-category: abstraction
 solid-description: Contract for gathering the usage entries of all accounts needed to compute period stats from a month start.
 */
protocol UsageEntryGathering {
    /// Returns nil when the collection window cannot be computed.
    func gather(accounts: [Account], monthStart: Date) -> CollectedEntries?
}
