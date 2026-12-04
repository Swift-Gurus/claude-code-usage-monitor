import Foundation

/// Parsed data from ~/.claude/stats-cache.json — Claude's built-in usage stats.
/// This is the authoritative source for token usage on Pro/Max plans.
public struct StatsCache: Sendable {
    public let dailyActivity: [DailyActivity]
    public let dailyModelTokens: [DailyModelTokens]
    public let modelUsage: [ModelUsage]
    public let totalSessions: Int
    public let totalMessages: Int

    /// Total output tokens across all models (primary rate-limit metric).
    public var totalOutputTokens: Int {
        modelUsage.reduce(0) { $0 + $1.outputTokens }
    }

    /// Total input tokens (including cache) across all models.
    public var totalInputTokens: Int {
        modelUsage.reduce(0) { $0 + $1.inputTokens + $1.cacheReadInputTokens + $1.cacheCreationInputTokens }
    }

    /// Daily output tokens for the current month.
    public func monthlyDailyTokens(calendar: Calendar = .current, now: Date = Date()) -> [Int: Int] {
        let month = StatsMonthWindow(calendar: calendar, now: now)
        guard let monthStartKey = month.startKey else {
            return [:]
        }
        var result: [Int: Int] = [:] // dayOfMonth → total output tokens
        for entry in dailyModelTokens where entry.date >= monthStartKey {
            if let day = month.dayOfMonth(forKey: entry.date) {
                result[day, default: 0] += entry.tokensByModel.values.reduce(0, +)
            }
        }
        return result
    }

    /// Average daily messages this month.
    public func monthlyAvgMessages(calendar: Calendar = .current, now: Date = Date()) -> Double {
        guard let monthStartKey = StatsMonthWindow(calendar: calendar, now: now).startKey else {
            return 0
        }
        let monthActivity = dailyActivity.filter { $0.date >= monthStartKey }
        guard !monthActivity.isEmpty else {
            return 0
        }
        let total = monthActivity.reduce(0) { $0 + $1.messageCount }
        return Double(total) / Double(monthActivity.count)
    }
}
