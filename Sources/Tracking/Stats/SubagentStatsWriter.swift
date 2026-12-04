import Foundation

/**
 solid-name: SubagentStatsWriter
 solid-category: service
 solid-description: Writes the per model subagent stats and the subagent details of an agent into its usage day folder. Work is skipped while
   the latest subagent change time is unchanged, and agents without a day folder, such as Codex, are not written.
 */
struct SubagentStatsWriter: SubagentStatsWriting {
    private let probe: SubagentActivityProbing
    private let bareChildren: BareChildLocating
    private let aggregator: SubagentStatsAggregating
    private let detailCollector: SubagentDetailCollecting
    private let dayDirectories: AgentDayDirectoryResolving
    private let files: AgentStatsFileWriting
    private let cache: ModificationValueCache<[String: SourceModelStats]>

    init(
        probe: SubagentActivityProbing,
        bareChildren: BareChildLocating,
        aggregator: SubagentStatsAggregating,
        detailCollector: SubagentDetailCollecting,
        dayDirectories: AgentDayDirectoryResolving,
        files: AgentStatsFileWriting,
        cache: ModificationValueCache<[String: SourceModelStats]>
    ) {
        self.probe = probe
        self.bareChildren = bareChildren
        self.aggregator = aggregator
        self.detailCollector = detailCollector
        self.dayDirectories = dayDirectories
        self.files = files
        self.cache = cache
    }

    func write(for agent: AgentInfo, day: String) -> SubagentWriteOutcome? {
        let activity = probe.activity(of: agent)
        // Skip if nothing to process at all
        // 37. filter
        guard activity.hasContent, cache.modificationDate(for: agent.sessionID) != activity.latestModification else {
            return nil
        }
        // Bare children are parsed once and reused for both the cost rollup and the detail list.
        let children = bareChildren.parseBareChildren(parentSessionID: agent.sessionID, in: activity.projectDir)
        let stats = aggregator.aggregate(directories: activity.directories.map(\.dir), bareChildren: children)
        // 39. caching
        cache.store(stats, modifiedAt: activity.latestModification, for: agent.sessionID)

        // Write {pid}.subagents.json to usage folder so UsageData can read it
        guard let dayDirectory = dayDirectories.dayDirectory(claudeDir: agent.claudeDir, source: agent.source, day: day) else {
            return nil
        }
        files.writeStats(stats, kind: .subagents, pid: agent.pid, in: dayDirectory)

        let details = detailCollector.details(for: agent, directories: activity.directories, bareChildren: children)
        if !details.isEmpty {
            // 44. write fo file vs SQL
            // 45. filename conventions
            files.writeStats(details, kind: .subagentDetails, pid: agent.pid, in: dayDirectory)
        }
        return SubagentWriteOutcome(dayDirectory: dayDirectory, details: details)
    }
}
