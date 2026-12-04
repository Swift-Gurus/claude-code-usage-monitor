import Foundation

/**
 solid-name: PeriodStats
 solid-category: model
 solid-description: Cost and line totals for one period, split by CLI and Commander source.
 */
public struct PeriodStats: Equatable {
    public var cost: Double = 0
    public var linesAdded: Int = 0
    public var linesRemoved: Int = 0
    public var cli = SourceStats()
    public var commander = SourceStats()

    public init(
        cost: Double = 0,
        linesAdded: Int = 0,
        linesRemoved: Int = 0,
        cli: SourceStats = SourceStats(),
        commander: SourceStats = SourceStats()
    ) {
        self.cost = cost
        self.linesAdded = linesAdded
        self.linesRemoved = linesRemoved
        self.cli = cli
        self.commander = commander
    }
}
