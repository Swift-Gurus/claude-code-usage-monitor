import Foundation

/**
 solid-name: UsageEntryGatherer
 solid-category: service
 solid-description: Collects and merges the entries of every scan target of the accounts, starting one day before the month start.
 */
struct UsageEntryGatherer: UsageEntryGathering {
    private let targets: UsageScanTargetProviding
    private let collector: UsageEntryCollecting
    private let calendar: Calendar

    init(targets: UsageScanTargetProviding, collector: UsageEntryCollecting, calendar: Calendar) {
        self.targets = targets
        self.collector = collector
        self.calendar = calendar
    }

    func gather(accounts: [Account], monthStart: Date) -> CollectedEntries? {
        // Collect entries from one extra day before monthStart so we have baseline
        // values for sessions that span the month boundary. Without this, long-running
        // sessions would have no `prev` entry and their full cumulative cost would be
        // attributed to the current period.
        guard let collectSince = calendar.date(byAdding: .day, value: -1, to: monthStart) else {
            return nil
        }
        return targets.targets(for: accounts).reduce(into: CollectedEntries()) { result, target in
            result.merge(collector.collectEntries(
                under: target.directory,
                source: target.source,
                since: collectSince,
                accountID: target.accountID
            ))
        }
    }
}
