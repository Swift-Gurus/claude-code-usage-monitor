import Foundation

/**
 solid-name: StatsReloadPipeline
 solid-category: service
 solid-description: Loads period stats by resolving the session files of the accounts, aggregating them by day and rolling them up for the
   given period boundaries.
 */
struct StatsReloadPipeline: Sendable {
    private let fileResolver: StatsSessionFileResolving
    private let fileAggregator: StatsFileAggregating
    private let rollupProvider: StatsRollupProviding

    init(
        fileResolver: StatsSessionFileResolving,
        fileAggregator: StatsFileAggregating,
        rollupProvider: StatsRollupProviding
    ) {
        self.fileResolver = fileResolver
        self.fileAggregator = fileAggregator
        self.rollupProvider = rollupProvider
    }

    func load(accounts: [Account], boundaries: PeriodBoundaries) async -> DayBucketedStatsRollup {
        let files = await fileResolver.resolveFiles(accounts: accounts, monthStart: boundaries.monthStart)
        let statsByDay = await fileAggregator.aggregate(files: files)
        return rollupProvider.rollup(statsByDay: statsByDay, boundaries: boundaries)
    }
}
