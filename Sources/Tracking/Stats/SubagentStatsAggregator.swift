import Foundation

/**
 solid-name: SubagentStatsAggregator
 solid-category: service
 solid-description: Merges the per model stats parsed from each subagent folder with the stats of the bare child sessions into one total.
 */
struct SubagentStatsAggregator: SubagentStatsAggregating {
    private let directoryCosts: SubagentDirectoryCostParsing

    init(directoryCosts: SubagentDirectoryCostParsing) {
        self.directoryCosts = directoryCosts
    }

    func aggregate(directories: [URL], bareChildren: [SubagentInfo]) -> [String: SourceModelStats] {
        var merged: [String: SourceModelStats] = [:]
        // Merge stats from standard subagent dirs
        // 38. calculating/updating stats
        for directory in directories {
            for (model, stats) in directoryCosts.parseSubagents(in: directory) {
                merged[model, default: SourceModelStats()].merge(stats)
            }
        }
        for child in bareChildren {
            let stats = SourceModelStats(cost: child.cost, linesAdded: child.linesAdded, linesRemoved: child.linesRemoved)
            merged[child.model, default: SourceModelStats()].merge(stats)
        }
        return merged
    }
}
