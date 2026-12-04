import Foundation

public extension StatsCache {
    /**
     solid-name: StatsCache.DailyActivity
     solid-category: model
     solid-description: Message, session and tool call counts for one day of the Claude stats cache.
     */
    struct DailyActivity: Sendable {
        public let date: String
        public let messageCount: Int
        public let sessionCount: Int
        public let toolCallCount: Int
    }
}
