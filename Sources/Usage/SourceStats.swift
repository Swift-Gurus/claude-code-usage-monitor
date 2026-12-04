import Foundation

/**
 solid-name: SourceStats
 solid-category: model
 solid-description: Totals for one agent source with breakdowns by model, subagent model and project.
 */
public struct SourceStats: Equatable {
    public var total = SourceModelStats()
    public var byModel: [String: SourceModelStats] = [:]
    public var subagentsByModel: [String: SourceModelStats] = [:]
    public var byProject: [String: ProjectStats] = [:]

    public init(
        total: SourceModelStats = SourceModelStats(),
        byModel: [String: SourceModelStats] = [:],
        subagentsByModel: [String: SourceModelStats] = [:],
        byProject: [String: ProjectStats] = [:]
    ) {
        self.total = total
        self.byModel = byModel
        self.subagentsByModel = subagentsByModel
        self.byProject = byProject
    }
}
