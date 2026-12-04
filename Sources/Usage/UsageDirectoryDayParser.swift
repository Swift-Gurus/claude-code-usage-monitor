import Foundation

/**
 solid-name: UsageDirectoryDayParser
 solid-category: service
 solid-description: Parses the start of day from a yyyy-MM-dd usage directory name.
 */
struct UsageDirectoryDayParser {
    private let calendar: Calendar
    private let formatter: DateFormatter

    init(calendar: Calendar, formatter: DateFormatter) {
        self.calendar = calendar
        self.formatter = formatter
    }

    func day(of directory: URL) -> Date? {
        formatter.date(from: directory.lastPathComponent).map { calendar.startOfDay(for: $0) }
    }
}
