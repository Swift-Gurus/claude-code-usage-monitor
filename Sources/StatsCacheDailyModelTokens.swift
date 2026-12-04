import Foundation

public extension StatsCache {
    /**
     solid-name: StatsCache.DailyModelTokens
     solid-category: model
     solid-description: Output tokens per model for one day of the Claude stats cache.
     */
    struct DailyModelTokens: Sendable {
        public let date: String
        public let tokensByModel: [String: Int] // model ID → output tokens
    }
}
