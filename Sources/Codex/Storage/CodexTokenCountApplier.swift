import Foundation

/**
 solid-name: CodexTokenCountApplier
 solid-category: service
 solid-description: Folds token count events into the rollout draft, updating token totals, context window and rate limits.
 */
struct CodexTokenCountApplier: CodexRolloutLineApplying {
    private let rateLimitMapper: CodexRateLimitMapping

    init(rateLimitMapper: CodexRateLimitMapping) {
        self.rateLimitMapper = rateLimitMapper
    }

    func apply(_ payload: CodexRolloutPayload, to draft: inout CodexRolloutDraft) {
        guard payload.type == "token_count" else {
            return
        }
        if let total = payload.info?.totalTokenUsage?.totalTokens {
            draft.totalTokens = total
        }
        if let current = payload.info?.lastTokenUsage?.totalTokens {
            draft.currentContextTokens = current
        }
        if let window = payload.info?.modelContextWindow {
            draft.contextWindow = window
        }
        if let limits = payload.rateLimits.flatMap(rateLimitMapper.rateLimits) {
            draft.rateLimits = limits
        }
    }
}
