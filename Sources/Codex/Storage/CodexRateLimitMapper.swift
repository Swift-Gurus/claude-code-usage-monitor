import Foundation

/**
 solid-name: CodexRateLimitMapping
 solid-category: abstraction
 solid-description: Contract for mapping Codex rate limit information into session rate limits.
 */
protocol CodexRateLimitMapping {
    func rateLimits(from info: CodexRateLimitInfo) -> RateLimits?
}

/**
 solid-name: CodexRateLimitMapper
 solid-category: service
 solid-description: Maps the primary and secondary Codex windows to five hour and seven day limits, dropping limits that carry no data.
 */
struct CodexRateLimitMapper: CodexRateLimitMapping {
    func rateLimits(from info: CodexRateLimitInfo) -> RateLimits? {
        let limits = RateLimits(
            fiveHour: info.primary.map { RateLimitWindow(usedPercentage: $0.usedPercent, resetsAt: $0.resetsAt) },
            sevenDay: info.secondary.map { RateLimitWindow(usedPercentage: $0.usedPercent, resetsAt: $0.resetsAt) }
        )
        return limits.hasData ? limits : nil
    }
}
