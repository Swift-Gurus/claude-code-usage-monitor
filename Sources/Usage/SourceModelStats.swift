import Foundation

/**
 solid-name: SourceModelStats
 solid-category: model
 solid-description: Cost and line totals for one model, source or project bucket.
 */
public struct SourceModelStats: Codable, Equatable {
    public var cost: Double = 0
    public var linesAdded: Int = 0
    public var linesRemoved: Int = 0

    public init(cost: Double = 0, linesAdded: Int = 0, linesRemoved: Int = 0) {
        self.cost = cost
        self.linesAdded = linesAdded
        self.linesRemoved = linesRemoved
    }
}
