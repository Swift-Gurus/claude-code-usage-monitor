import Foundation

/**
 solid-name: UsageStatsCalculator
 solid-category: service
 solid-description: Builds process timelines from collected entries, removes duplicate processes with the injected mergers in order, and rolls
   the remaining timelines up into period stats.
 */
struct UsageStatsCalculator: UsageStatsCalculating {
    private let timelineBuilder: PIDTimelineBuilder
    private let mergers: [PIDTimelineMerging]
    private let rollupCalculator: UsageRollupCalculator

    init(timelineBuilder: PIDTimelineBuilder, mergers: [PIDTimelineMerging], rollupCalculator: UsageRollupCalculator) {
        self.timelineBuilder = timelineBuilder
        self.mergers = mergers
        self.rollupCalculator = rollupCalculator
    }

    /// .dat stores cumulative session cost, so a PID spanning multiple days has entries in each
    /// day's folder. Only the latest day per PID counts, and for each period its incremental cost
    /// is the latest value minus the entry before the period started.
    /// Key includes source to avoid CLI/Commander PID collisions for the same project.
    ///
    /// Session-aware dedup: Claude Code may restart its process (new PID) while keeping the
    /// same session (same JSONL file / session_id). Multiple PIDs then write .dat files with
    /// the same cumulative cost, inflating totals. The mergers collapse them.
    func calculate(from collected: CollectedEntries, boundaries: PeriodBoundaries) -> UsageStatsSnapshot {
        let timelines = timelineBuilder.timelines(from: collected, boundaries: boundaries)
        let deduplicated = mergers.reduce(timelines) { $1.merge($0) }
        return rollupCalculator.rollup(deduplicated, boundaries: boundaries)
    }
}
