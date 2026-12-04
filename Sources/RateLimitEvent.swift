import Foundation

/**
 solid-name: RateLimitEvent
 solid-category: model
 solid-description: Rate limit event extracted from JSONL session logs with its timestamp, message, session and reset time.
 */
public struct RateLimitEvent: Sendable {
    public let timestamp: Date
    public let message: String // e.g. "You've hit your limit · resets 3pm (America/Toronto)"
    public let sessionID: String
    public let resetsAt: Double? // Unix epoch from live agent data, if available
}
