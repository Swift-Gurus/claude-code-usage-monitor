import Foundation

/**
 solid-name: DesktopSessionUsage
 solid-category: model
 solid-description: The cost, context, line changes and duration of a desktop session, summed over its transcript and its subagents.
 */
struct DesktopSessionUsage {
    let cost: Double
    let contextPercent: Int
    let linesAdded: Int
    let linesRemoved: Int
    let durationMs: Double
}
