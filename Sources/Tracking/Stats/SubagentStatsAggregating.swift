import Foundation

/**
 solid-name: SubagentStatsAggregating
 solid-category: abstraction
 solid-description: Contract for rolling the cost and line changes of subagent folders and bare child sessions up per model.
 */
protocol SubagentStatsAggregating {
    func aggregate(directories: [URL], bareChildren: [SubagentInfo]) -> [String: SourceModelStats]
}
