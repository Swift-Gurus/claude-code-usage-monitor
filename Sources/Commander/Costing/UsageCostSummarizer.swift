import Foundation

/**
 solid-name: UsageCostSummarizing
 solid-category: abstraction
 solid-description: Contract for pricing message usage records and summarizing the cost overall and per model.
 */
protocol UsageCostSummarizing {
    func summarize(_ records: [MessageUsageRecord]) -> UsageCostSummary
}

/**
 solid-name: UsageCostSummarizer
 solid-category: service
 solid-description: Prices every message record with its resolved model, sums the cost overall and per model display name and finds the
   most common model.
 */
struct UsageCostSummarizer: UsageCostSummarizing {
    private let modelResolver: ModelResolving
    private let costCalculator: UsageCostCalculating

    init(modelResolver: ModelResolving, costCalculator: UsageCostCalculating) {
        self.modelResolver = modelResolver
        self.costCalculator = costCalculator
    }

    func summarize(_ records: [MessageUsageRecord]) -> UsageCostSummary {
        var modelCounts: [String: Int] = [:]
        var costByModelName: [String: Double] = [:]
        var totalCost = 0.0
        for record in records {
            modelCounts[record.model, default: 0] += 1
            let resolved = modelResolver.resolve(modelID: record.model)
            let cost = costCalculator.cost(for: record.tokenUsage, model: resolved)
            totalCost += cost
            costByModelName[resolved.displayName, default: 0] += cost
        }
        return UsageCostSummary(
            totalCost: totalCost,
            costByModelName: costByModelName,
            dominantModelID: modelCounts.max { $0.value < $1.value }?.key ?? ""
        )
    }
}
