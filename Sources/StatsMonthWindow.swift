import Foundation

/**
 solid-name: StatsMonthWindow
 solid-category: model
 solid-description: The yyyy-MM-dd key of the first day of a month and a day-of-month lookup for day keys, shared by monthly stats calculations.
 */
struct StatsMonthWindow {
    let startKey: String?
    private let calendar: Calendar
    private let formatter: DateFormatter

    init(calendar: Calendar, now: Date) {
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "yyyy-MM-dd"
        self.calendar = calendar
        formatter = dayFormatter
        startKey = calendar.date(from: calendar.dateComponents([.year, .month], from: now))
            .map { dayFormatter.string(from: $0) }
    }

    func dayOfMonth(forKey key: String) -> Int? {
        formatter.date(from: key).map { calendar.component(.day, from: $0) }
    }
}
