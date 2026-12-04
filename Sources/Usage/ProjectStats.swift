import Foundation

/**
 solid-name: ProjectStats
 solid-category: model
 solid-description: Main-session and subagent totals for one project.
 */
public struct ProjectStats: Equatable {
    public var main = SourceModelStats()
    public var subagents = SourceModelStats()

    public init(main: SourceModelStats = SourceModelStats(), subagents: SourceModelStats = SourceModelStats()) {
        self.main = main
        self.subagents = subagents
    }
}
