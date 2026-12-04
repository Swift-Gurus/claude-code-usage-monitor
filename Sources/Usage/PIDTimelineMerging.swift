import Foundation

/**
 solid-name: PIDTimelineMerging
 solid-category: abstraction
 solid-description: Contract for removing timelines that duplicate another process, keyed by PID and source.
 */
protocol PIDTimelineMerging {
    func merge(_ timelines: [String: PIDTimeline]) -> [String: PIDTimeline]
}
