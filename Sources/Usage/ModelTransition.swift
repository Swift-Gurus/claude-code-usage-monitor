import Foundation

/**
 solid-name: ModelTransition
 solid-category: model
 solid-description: One point of a session's model history, the cumulative cost and lines recorded when a model became active.
 */
struct ModelTransition: Equatable {
    let cost: Double
    let linesAdded: Int
    let linesRemoved: Int
    let model: String
}
