import Foundation

/**
 solid-name: UsageData
 solid-category: viewmodel
 solid-description: Observable day, week, month and per-account usage stats. Reloads them by gathering entries for its accounts, calculating
   period stats for the current boundaries and publishing the snapshot.
 */
@Observable
public final class UsageData {
    public var day = PeriodStats()
    public var week = PeriodStats()
    public var month = PeriodStats()

    /// Per-account breakdown. Key is Account.id.
    public var byAccount: [UUID: AccountPeriodStats] = [:]

    public var accounts: [Account]

    private let gatherer: UsageEntryGathering
    private let calculator: UsageStatsCalculating
    private let boundariesProvider: PeriodBoundariesProviding

    init(
        accounts: [Account],
        gatherer: UsageEntryGathering,
        calculator: UsageStatsCalculating,
        boundariesProvider: PeriodBoundariesProviding
    ) {
        self.accounts = accounts
        self.gatherer = gatherer
        self.calculator = calculator
        self.boundariesProvider = boundariesProvider
        reload()
    }

    public func reload() {
        let boundaries = boundariesProvider.boundaries(now: Date())
        guard let collected = gatherer.gather(accounts: accounts, monthStart: boundaries.monthStart) else {
            return
        }
        let snapshot = calculator.calculate(from: collected, boundaries: boundaries)
        day = snapshot.day
        week = snapshot.week
        month = snapshot.month
        byAccount = snapshot.byAccount
    }
}
