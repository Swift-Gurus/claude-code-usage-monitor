import Foundation

/**
 solid-name: UsageRollupCalculator
 solid-category: service
 solid-description: Rolls deduplicated process timelines up into day, week and month totals and per-account stats with daily month costs.
 */
struct UsageRollupCalculator {
    private let accumulator: UsageContributionAccumulator
    private let calendar: Calendar

    init(accumulator: UsageContributionAccumulator, calendar: Calendar) {
        self.accumulator = accumulator
        self.calendar = calendar
    }

    func rollup(_ timelines: [String: PIDTimeline], boundaries: PeriodBoundaries) -> UsageStatsSnapshot {
        var snapshot = UsageStatsSnapshot()
        for timeline in timelines.values {
            for period in UsagePeriod.allCases {
                // Subtract the pre-period baseline if the session spans from before the period start
                guard let entry = timeline.entry(in: period, boundaries: boundaries) else { continue }
                add(timeline.contribution(of: entry), period: period, to: &snapshot)
            }
        }
        return snapshot
    }

    private func add(_ contribution: UsageContribution, period: UsagePeriod, to snapshot: inout UsageStatsSnapshot) {
        let entry = contribution.entry
        accumulator.accumulate(contribution, into: &snapshot[keyPath: period.snapshotPath])
        accumulator.accumulate(
            contribution,
            into: &snapshot.byAccount[entry.accountID, default: AccountPeriodStats()][keyPath: period.accountPath]
        )
        if period == .month {
            // Track daily cost for burn rate (attribute to the latest day)
            let dayOfMonth = calendar.component(.day, from: entry.day)
            snapshot.byAccount[entry.accountID, default: AccountPeriodStats()].dailyCosts[dayOfMonth, default: 0] += entry.cost
        }
    }
}
