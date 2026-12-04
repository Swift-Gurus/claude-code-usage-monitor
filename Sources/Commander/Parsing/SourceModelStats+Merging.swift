import Foundation

extension SourceModelStats {
    /// Adds the cost and line counts of `other` to this value.
    mutating func merge(_ other: SourceModelStats) {
        cost += other.cost
        linesAdded += other.linesAdded
        linesRemoved += other.linesRemoved
    }
}
