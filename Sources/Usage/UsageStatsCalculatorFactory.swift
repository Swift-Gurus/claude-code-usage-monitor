import Foundation

/**
 solid-name: UsageStatsCalculatorFactory
 solid-category: factory
 solid-description: Builds the usage stats calculator with its timeline builder, duplicate mergers and rollup calculator.
 */
struct UsageStatsCalculatorFactory {
    func makeCalculator(calendar: Calendar) -> UsageStatsCalculator {
        UsageStatsCalculator(
            timelineBuilder: PIDTimelineBuilder(),
            mergers: [ExactDuplicatePIDMerger(), SharedSessionPIDMerger()],
            rollupCalculator: UsageRollupCalculator(
                accumulator: UsageContributionAccumulator(breakdownCalculator: ModelBreakdownCalculator()),
                calendar: calendar
            )
        )
    }
}
