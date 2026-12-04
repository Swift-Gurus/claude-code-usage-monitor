import Foundation

/**
 solid-name: StatsCacheJSON
 solid-category: test-fixture
 solid-description: Sample stats-cache.json content with activity, daily model tokens and model usage across a month boundary.
 */
struct StatsCacheJSON {
    let content = """
    {
      "totalSessions": 7,
      "totalMessages": 120,
      "dailyActivity": [
        {"date": "2026-02-28", "messageCount": 100, "sessionCount": 1, "toolCallCount": 5},
        {"date": "2026-03-01", "messageCount": 10, "sessionCount": 2, "toolCallCount": 3},
        {"date": "2026-03-02", "messageCount": 20, "sessionCount": 1, "toolCallCount": 4},
        {"messageCount": 5}
      ],
      "dailyModelTokens": [
        {"date": "2026-02-28", "tokensByModel": {"opus": 999}},
        {"date": "2026-03-01", "tokensByModel": {"opus": 100, "sonnet": 50}},
        {"date": "2026-03-02", "tokensByModel": {"opus": 30}},
        {"date": "2026-03-02", "tokensByModel": {"haiku": 5}}
      ],
      "modelUsage": {
        "opus": {"inputTokens": 10, "outputTokens": 20, "cacheReadInputTokens": 30, "cacheCreationInputTokens": 40}
      }
    }
    """
}
