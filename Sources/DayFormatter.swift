import Foundation

/**
 solid-name: DayFormatter
 solid-category: service
 solid-description: DateFormatter-backed day formatter matching the yyyy-MM-dd convention used elsewhere in the app.
 */
public struct DayFormatter: DayFormatting {
    private let formatter: DateFormatter

    public init() {
        formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
    }

    public func dayString(from date: Date) -> String {
        formatter.string(from: date)
    }
}
