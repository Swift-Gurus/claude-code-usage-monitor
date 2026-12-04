import Foundation

/**
 solid-name: StatsCacheParser
 solid-category: service
 solid-description: Parses the JSON of a Claude stats-cache.json file into a StatsCache with its daily activity, daily model tokens and model usage.
 */
struct StatsCacheParser {
    func parse(_ data: Data) -> StatsCache? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return StatsCache(
            dailyActivity: dailyActivity(in: json),
            dailyModelTokens: dailyModelTokens(in: json),
            modelUsage: modelUsage(in: json),
            totalSessions: json["totalSessions"] as? Int ?? 0,
            totalMessages: json["totalMessages"] as? Int ?? 0
        )
    }

    private func dailyActivity(in json: [String: Any]) -> [StatsCache.DailyActivity] {
        (json["dailyActivity"] as? [[String: Any]] ?? []).compactMap { entry -> StatsCache.DailyActivity? in
            guard let date = entry["date"] as? String else {
                return nil
            }
            return StatsCache.DailyActivity(
                date: date,
                messageCount: entry["messageCount"] as? Int ?? 0,
                sessionCount: entry["sessionCount"] as? Int ?? 0,
                toolCallCount: entry["toolCallCount"] as? Int ?? 0
            )
        }
    }

    private func dailyModelTokens(in json: [String: Any]) -> [StatsCache.DailyModelTokens] {
        (json["dailyModelTokens"] as? [[String: Any]] ?? []).compactMap { entry -> StatsCache.DailyModelTokens? in
            guard let date = entry["date"] as? String,
                  let tokens = entry["tokensByModel"] as? [String: Int] else { return nil }
            return StatsCache.DailyModelTokens(date: date, tokensByModel: tokens)
        }
    }

    private func modelUsage(in json: [String: Any]) -> [StatsCache.ModelUsage] {
        let modelUsageDict = json["modelUsage"] as? [String: [String: Any]] ?? [:]
        return modelUsageDict.map { modelID, info -> StatsCache.ModelUsage in
            StatsCache.ModelUsage(
                modelID: modelID,
                inputTokens: info["inputTokens"] as? Int ?? 0,
                outputTokens: info["outputTokens"] as? Int ?? 0,
                cacheReadInputTokens: info["cacheReadInputTokens"] as? Int ?? 0,
                cacheCreationInputTokens: info["cacheCreationInputTokens"] as? Int ?? 0
            )
        }
    }
}
