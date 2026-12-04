/**
 solid-name: StatusBarPeriod
 solid-category: model
 solid-description: Chooses the time period whose cost the status bar shows, with its label and prefix.
 */
public enum StatusBarPeriod: String, CaseIterable {
    case day, month, week

    /// Explicit so the picker order does not depend on the (alphabetical) case declaration order.
    public static var allCases: [Self] {
        [.day, .week, .month]
    }

    public var label: String {
        switch self {
        case .day:
            "Today"

        case .week:
            "Week"

        case .month:
            "Month"
        }
    }

    public var prefix: String {
        switch self {
        case .day:
            "D"

        case .week:
            "W"

        case .month:
            "M"
        }
    }
}
