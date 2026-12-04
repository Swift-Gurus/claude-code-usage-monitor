import Foundation

/**
 solid-name: UsageDataFactory
 solid-category: factory
 solid-description: Builds UsageData for a set of accounts with the real account directories, calculator and period boundaries. The composition
   root and previews use it instead of constructing UsageData collaborators.
 */
public struct UsageDataFactory {
    public init() {}

    public func makeUsageData(accounts: [Account] = [.default]) -> UsageData {
        makeUsageData(
            accounts: accounts,
            gatherer: UsageEntryGathererFactory().makeGatherer(targets: AccountUsageScanTargets(), calendar: .current)
        )
    }

    func makeUsageData(accounts: [Account], gatherer: UsageEntryGathering) -> UsageData {
        UsageData(
            accounts: accounts,
            gatherer: gatherer,
            calculator: UsageStatsCalculatorFactory().makeCalculator(calendar: .current),
            boundariesProvider: DefaultPeriodBoundariesProvider()
        )
    }
}
