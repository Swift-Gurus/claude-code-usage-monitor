import Foundation

/**
 solid-name: ClockTimeParser
 solid-category: service
 solid-description: Parses a clock time such as 3pm, 3:30pm or 15:00 in a time zone into its hour and minute.
 */
struct ClockTimeParser {
    private let calendar: Calendar

    init(calendar: Calendar) {
        self.calendar = calendar
    }

    /// Hour and minute of the time string as seen in `timeZone`, or nil when no known format matches.
    func hourAndMinute(from timeString: String, in timeZone: TimeZone) -> (hour: Int, minute: Int)? {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")

        for format in ["h:mma", "ha", "HH:mm", "H:mm"] {
            formatter.dateFormat = format
            guard let parsed = formatter.date(from: timeString) else { continue }
            let components = calendar.dateComponents(in: timeZone, from: parsed)
            return components.hour.map { ($0, components.minute ?? 0) }
        }
        return nil
    }
}
