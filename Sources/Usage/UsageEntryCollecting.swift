import Foundation

/**
 solid-name: UsageEntryCollecting
 solid-category: abstraction
 solid-description: Contract for collecting usage entries from filesystem directories. Scans date-organized directories for .dat, .models,
    .agent.json, .project, and .subagents.json files and returns parsed results.
 */
protocol UsageEntryCollecting {
    func collectEntries(
        under root: URL,
        source: AgentSource,
        since monthStart: Date,
        accountID: UUID
    ) -> CollectedEntries
}
