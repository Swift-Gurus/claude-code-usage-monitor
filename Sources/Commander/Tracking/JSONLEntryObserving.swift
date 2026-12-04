import Foundation

/**
 solid-name: JSONLEntryObserving
 solid-category: abstraction
 solid-description: Contract for a tracker that watches decoded transcript entries one by one and accumulates a single statistic.
 */
protocol JSONLEntryObserving: AnyObject {
    func observe(_ entry: JSONLEntry)
}
