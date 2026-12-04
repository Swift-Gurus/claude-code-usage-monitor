import Foundation

/**
 solid-name: UsageCostCalculating
 solid-category: abstraction
 solid-description: Contract for computing the USD cost of token usage for a model.
 */
protocol UsageCostCalculating {
    func cost(for usage: TokenUsage, model: ClaudeModel) -> Double
}

/**
 solid-name: PriceCalculatorAdapter
 solid-category: utility
 solid-description: Adapts PriceCalculator's static API to the UsageCostCalculating protocol for dependency injection.
 */
struct PriceCalculatorAdapter: UsageCostCalculating {
    func cost(for usage: TokenUsage, model: ClaudeModel) -> Double {
        PriceCalculator.cost(for: usage, model: model)
    }
}
