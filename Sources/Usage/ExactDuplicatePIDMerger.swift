import Foundation

/**
 solid-name: ExactDuplicatePIDMerger
 solid-category: service
 solid-description: Drops processes whose latest entry duplicates another process on the same day, keeping the one with a prior-day entry
   or a known session ID.
 */
struct ExactDuplicatePIDMerger: PIDTimelineMerging {
    /// Exact-content duplicate detection.
    /// If two PIDs have identical (cost, linesAdded, linesRemoved) on the same day and source,
    /// they almost certainly represent the same session under different PIDs.
    /// Keep the one with a prior-day entry (for proper incremental calculation),
    /// or the one with a known sessionID.
    func merge(_ timelines: [String: PIDTimeline]) -> [String: PIDTimeline] {
        var mergedKeys: Set<String> = []

        for (key, timeline) in timelines where !mergedKeys.contains(key) {
            for (otherKey, other) in timelines where otherKey > key && !mergedKeys.contains(otherKey) {
                guard timeline.latest.isDuplicate(of: other.latest) else { continue }
                mergedKeys.insert(timeline.isPreferred(over: other) ? otherKey : key)
            }
        }
        return timelines.filter { !mergedKeys.contains($0.key) }
    }
}
