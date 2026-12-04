import Foundation

public extension StatsCache {
    /**
     solid-name: StatsCache.ModelUsage
     solid-category: model
     solid-description: Input, output and cache token totals for one model of the Claude stats cache.
     */
    struct ModelUsage: Sendable {
        public let modelID: String
        public let inputTokens: Int
        public let outputTokens: Int
        public let cacheReadInputTokens: Int
        public let cacheCreationInputTokens: Int
    }
}
