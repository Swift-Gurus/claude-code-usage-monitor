import Foundation

/**
 solid-name: SharedSessionPIDMerger
 solid-category: service
 solid-description: Merges processes that share a session ID and source into the one with the highest cumulative cost, carrying over the
   earliest previous entry and baselines of the others.
 */
struct SharedSessionPIDMerger: PIDTimelineMerging {
    /// Merge PIDs that share a sessionID — keep highest-cost latest, earliest previous.
    /// This handles the case where the same session restarts under a new PID with a higher
    /// cumulative cost (not byte-identical, so exact duplicate detection doesn't catch it).
    func merge(_ timelines: [String: PIDTimeline]) -> [String: PIDTimeline] {
        var result = timelines
        var mergedKeys: Set<String> = []
        var sessionToCanonical: [String: String] = [:] // "sessionID\tsource" → canonical PID key

        for (key, timeline) in timelines {
            guard let sessionID = timeline.sessionID, !sessionID.isEmpty else { continue }
            let sessionKey = "\(sessionID)\t\(timeline.latest.source.rawValue)"

            guard let canonicalKey = sessionToCanonical[sessionKey], let canonical = timelines[canonicalKey] else {
                sessionToCanonical[sessionKey] = key
                continue
            }
            // Keep the PID with the highest cost as the canonical latest
            let pidWins = timeline.latest.cost >= canonical.latest.cost
            let winnerKey = pidWins ? key : canonicalKey
            let loserKey = pidWins ? canonicalKey : key
            if let loser = result[loserKey] {
                result[winnerKey]?.absorb(loser)
            }
            mergedKeys.insert(loserKey)
            sessionToCanonical[sessionKey] = winnerKey
        }
        return result.filter { !mergedKeys.contains($0.key) }
    }
}
