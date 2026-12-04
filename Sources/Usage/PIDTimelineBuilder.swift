import Foundation

/**
 solid-name: PIDTimelineBuilder
 solid-category: service
 solid-description: Builds one timeline per process from collected entries, tracking the latest and previous entries, the last entry before each
   period boundary, the session ID, the model history and the subagent stats.
 */
struct PIDTimelineBuilder {
    func timelines(from collected: CollectedEntries, boundaries: PeriodBoundaries) -> [String: PIDTimeline] {
        // Build PID → sessionID map from entries (propagate across days for same PID)
        var sessions: [String: String] = [:] // "PID\tsource" → sessionID
        for entry in collected.entries where !entry.sessionID.isEmpty {
            sessions[entry.key] = entry.sessionID
        }

        // Build per-PID latest/previous, and track the last entry before each period boundary
        // for correct incremental calculations.
        var timelines: [String: PIDTimeline] = [:]
        for entry in collected.entries.sorted(by: { $0.day < $1.day }) {
            if timelines[entry.key] == nil {
                timelines[entry.key] = PIDTimeline(first: entry, boundaries: boundaries)
            } else {
                timelines[entry.key]?.append(entry, boundaries: boundaries)
            }
        }

        for key in timelines.keys {
            timelines[key]?.sessionID = sessions[key]
            timelines[key]?.history = collected.histories[key] ?? []
            timelines[key]?.subagents = collected.subagents[key] ?? [:]
        }
        return timelines
    }
}
