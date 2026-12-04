import Foundation

/**
 solid-name: MessageUsageRecord
 solid-category: model
 solid-description: Final token usage of one assistant message together with the model that produced it.
 */
struct MessageUsageRecord {
    let model: String
    let input: Int
    let output: Int
    let cacheCreation: Int
    let cacheRead: Int

    var totalInputTokens: Int {
        input + cacheCreation + cacheRead
    }

    var tokenUsage: TokenUsage {
        TokenUsage(
            inputTokens: input,
            outputTokens: output,
            cacheCreationTokens: cacheCreation,
            cacheReadTokens: cacheRead
        )
    }
}
