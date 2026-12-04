import Foundation

/**
 solid-name: ModelResolving
 solid-category: abstraction
 solid-description: Contract for resolving a raw model ID string into a known ClaudeModel with display name and pricing.
 */
protocol ModelResolving {
    func resolve(modelID: String) -> ClaudeModel
}

/**
 solid-name: ClaudeModelAdapter
 solid-category: utility
 solid-description: Adapts ClaudeModel's static from(modelID:) API to the ModelResolving protocol for dependency injection.
 */
struct ClaudeModelAdapter: ModelResolving {
    func resolve(modelID: String) -> ClaudeModel {
        ClaudeModel.from(modelID: modelID)
    }
}
