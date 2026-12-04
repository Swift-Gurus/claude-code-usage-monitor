import Foundation

/**
 solid-name: RateLimitResetTimeParser
 solid-category: service
 solid-description: Parses a rate limit message such as "resets 3pm (America/Toronto)" into the Unix timestamp of the next reset after the event.
 */
struct RateLimitResetTimeParser {
    private let clockParser: ClockTimeParser
    private let calendar: Calendar

    init(clockParser: ClockTimeParser, calendar: Calendar) {
        self.clockParser = clockParser
        self.calendar = calendar
    }

    func resetTimestamp(from message: String, relativeTo eventDate: Date) -> Double? {
        guard let range = message.range(of: "resets ", options: .caseInsensitive) else {
            return nil
        }
        let after = String(message[range.upperBound...])

        // Extract timezone from parentheses
        var tzID: String?
        if let openParen = after.firstIndex(of: "("),
           let closeParen = after.firstIndex(of: ")") {
            tzID = String(after[after.index(after: openParen) ..< closeParen])
        }
        let tz = tzID.flatMap { TimeZone(identifier: $0) } ?? .current

        // Extract time string before the parenthesis
        let timeStr = (after.firstIndex(of: "(").map { String(after[..<$0]) } ?? after)
            .trimmingCharacters(in: .whitespaces)
            .lowercased()

        // Parse hour/minute from "3pm", "3:30pm", "15:00"
        guard let clock = clockParser.hourAndMinute(from: timeStr, in: tz),
              let resetDate = resetDate(on: eventDate, hour: clock.hour, minute: clock.minute, in: tz) else {
            return nil
        }

        // If reset time is before the event, it must be the next day
        var zonedCalendar = calendar
        zonedCalendar.timeZone = tz
        let finalDate = resetDate < eventDate
            ? zonedCalendar.date(byAdding: .day, value: 1, to: resetDate) ?? resetDate
            : resetDate
        return finalDate.timeIntervalSince1970
    }

    /// Build the reset date: event's date + parsed time in the correct timezone
    private func resetDate(on eventDate: Date, hour: Int, minute: Int, in timeZone: TimeZone) -> Date? {
        var zonedCalendar = calendar
        zonedCalendar.timeZone = timeZone
        let eventDay = zonedCalendar.dateComponents([.year, .month, .day], from: eventDate)
        var components = DateComponents()
        components.year = eventDay.year
        components.month = eventDay.month
        components.day = eventDay.day
        components.hour = hour
        components.minute = minute
        components.timeZone = timeZone
        return zonedCalendar.date(from: components)
    }
}
