import Foundation

/**
 solid-name: CollectedEntries
 solid-category: model
 solid-description: Value type holding the results of a filesystem scan for usage data. Contains parsed .dat entries, model transition histories, and
    subagent per-model stats collected from date directories, and merges with other scan results.
 */
struct CollectedEntries {
    var entries: [DatEntry] = []
    var histories: [String: [ModelTransition]] = [:]
    var subagents: [String: [String: SourceModelStats]] = [:]

    /// Appends the entries of `other` and lets its histories and subagent stats win on key collisions.
    mutating func merge(_ other: Self) {
        entries.append(contentsOf: other.entries)
        histories.merge(other.histories) { $1 }
        subagents.merge(other.subagents) { $1 }
    }
}
