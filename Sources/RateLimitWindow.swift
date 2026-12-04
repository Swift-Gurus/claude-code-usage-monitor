import Foundation

/**
 solid-name: RateLimitWindow
 solid-category: model
 solid-description: Rate limit window data of five hours or seven days, with the used percentage and the reset time.
 */
public struct RateLimitWindow: Codable {
    enum CodingKeys: String, CodingKey {
        case usedPercentage = "used_pct"
        case resetsAt = "resets_at"
    }

    private static let durationFormatter: DateComponentsFormatter = {
        let f = DateComponentsFormatter()
        f.allowedUnits = [.day, .hour, .minute]
        f.unitsStyle = .abbreviated
        f.maximumUnitCount = 2
        return f
    }()

    public let usedPercentage: Double?
    public let resetsAt: Double? // Unix epoch seconds

    /// Time remaining until reset, e.g. "2h 19m" or "6d 23h".
    public var resetsInText: String? {
        guard let resets = resetsAt else {
            return nil
        }
        let remaining = resets - Date().timeIntervalSince1970
        guard remaining > 0 else {
            return nil
        }
        return Self.durationFormatter.string(from: remaining)
    }

    public init(usedPercentage: Double? = nil, resetsAt: Double? = nil) {
        self.usedPercentage = usedPercentage
        self.resetsAt = resetsAt
    }
}
