import Foundation

/**
 solid-name: CodexRolloutDraft
 solid-category: model
 solid-description: Accumulates session metadata, usage counters and rate limits while the lines of a rollout are read.
 */
struct CodexRolloutDraft {
    var title: String
    var cwd = ""
    var model = ""
    var updatedAt = Date.distantPast
    var startedAt = Date.distantPast
    var totalTokens = 0
    var currentContextTokens = 0
    var contextWindow = 0
    var rateLimits: RateLimits?

    init(title: String) {
        self.title = title
    }
}
