import Foundation

/**
 solid-name: UsageCostSummary
 solid-category: model
 solid-description: Total cost of a set of message usage records, the cost per model display name and the most frequent model ID.
 */
struct UsageCostSummary {
    let totalCost: Double
    let costByModelName: [String: Double]
    let dominantModelID: String
}
