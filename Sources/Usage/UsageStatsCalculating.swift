import Foundation

/**
 solid-name: UsageStatsCalculating
 solid-category: abstraction
 solid-description: Contract for turning collected usage entries into day, week and month stats for given period boundaries.
 */
protocol UsageStatsCalculating {
    func calculate(from collected: CollectedEntries, boundaries: PeriodBoundaries) -> UsageStatsSnapshot
}
