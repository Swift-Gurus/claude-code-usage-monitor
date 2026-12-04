import Foundation

/**
 solid-name: MessageUsageSummary
 solid-category: model
 solid-description: Unique per-message usage records of a transcript with the last input size and the first and last models seen.
 */
struct MessageUsageSummary {
    let records: [MessageUsageRecord]
    let lastInputTokens: Int
    let firstModel: String
    let lastModel: String

    /// Sum across unique messages.
    var totalUsage: TokenUsage {
        TokenUsage(
            inputTokens: records.reduce(0) { $0 + $1.input },
            outputTokens: records.reduce(0) { $0 + $1.output },
            cacheCreationTokens: records.reduce(0) { $0 + $1.cacheCreation },
            cacheReadTokens: records.reduce(0) { $0 + $1.cacheRead }
        )
    }
}
