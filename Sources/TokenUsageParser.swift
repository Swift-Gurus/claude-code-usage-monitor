/**
 solid-name: TokenUsageParsing
 solid-category: abstraction
 solid-description: Contract for reading token usage counters from a raw usage dictionary.
 */
protocol TokenUsageParsing {
    func usage(from raw: [String: Any]) -> TokenUsage
}

/**
 solid-name: TokenUsageParser
 solid-category: service
 solid-description: Reads input, output and cache token counters from a raw usage dictionary, treating missing counters as zero.
 */
struct TokenUsageParser: TokenUsageParsing {
    /// Same field names as JSONLParser's private `Usage` type.
    func usage(from raw: [String: Any]) -> TokenUsage {
        TokenUsage(
            inputTokens: raw["input_tokens"] as? Int ?? 0,
            outputTokens: raw["output_tokens"] as? Int ?? 0,
            cacheCreationTokens: raw["cache_creation_input_tokens"] as? Int ?? 0,
            cacheReadTokens: raw["cache_read_input_tokens"] as? Int ?? 0
        )
    }
}
