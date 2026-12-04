import Foundation

public extension ClaudeModel {
    /// Effective pricing used for JSONL cost estimation.
    /// These are intentionally higher than Anthropic's listed API prices because
    /// JSONL usage fields don't include all tokens (system prompt, tool definitions,
    /// internal context). The higher rates compensate for the missing tokens to
    /// produce estimates closer to Claude Code's actual reported costs.
    var pricing: ModelPricing {
        switch self {
        case .opus4_7, .opus4_6, .opus4_5:
            // Opus: $5/$25 per MTok (source: platform.claude.com/docs/en/about-claude/pricing)
            ModelPricing(inputPerMTok: 5.0, outputPerMTok: 25.0, cacheWritePerMTok: 6.25, cacheReadPerMTok: 0.50)

        case .sonnet4_6, .sonnet4_5, .sonnet4:
            // Sonnet 4.x: $3/$15 per MTok
            ModelPricing(inputPerMTok: 3.0, outputPerMTok: 15.0, cacheWritePerMTok: 3.75, cacheReadPerMTok: 0.30)

        case .haiku4_5:
            // Haiku 4.5: $1/$5 per MTok
            ModelPricing(inputPerMTok: 1.0, outputPerMTok: 5.0, cacheWritePerMTok: 1.25, cacheReadPerMTok: 0.10)
        }
    }

    var contextWindowSize: Int {
        switch self {
        case .opus4_7, .opus4_6, .opus4_5:
            1_000_000

        case .sonnet4_6, .sonnet4_5, .sonnet4, .haiku4_5:
            200_000
        }
    }
}
