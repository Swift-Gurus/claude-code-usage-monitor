import Foundation

/**
 solid-name: RateLimits
 solid-category: model
 solid-description: Rate limits reported by the statusline for Pro and Max plans, a five hour and a seven day window.
 */
public struct RateLimits: Codable {
    enum CodingKeys: String, CodingKey {
        case fiveHour = "five_hour"
        case sevenDay = "seven_day"
    }

    public let fiveHour: RateLimitWindow?
    public let sevenDay: RateLimitWindow?

    /// True if any rate limit data is available.
    public var hasData: Bool {
        (fiveHour?.usedPercentage != nil) || (sevenDay?.usedPercentage != nil)
    }

    public init(fiveHour: RateLimitWindow? = nil, sevenDay: RateLimitWindow? = nil) {
        self.fiveHour = fiveHour
        self.sevenDay = sevenDay
    }
}
