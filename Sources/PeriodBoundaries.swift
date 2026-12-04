import Foundation

/// Today/week-start/month-start boundaries for period rollups, matching UsageData's
/// Monday-start week convention.
struct PeriodBoundaries: Sendable {
    let today: Date
    let weekStart: Date
    let monthStart: Date

    init(now: Date, calendar: Calendar) {
        let startOfToday = calendar.startOfDay(for: now)
        let weekday = calendar.component(.weekday, from: now)
        let daysSinceMonday = (weekday + 5) % 7
        today = startOfToday
        weekStart = calendar.date(byAdding: .day, value: -daysSinceMonday, to: startOfToday) ?? startOfToday
        monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? startOfToday
    }
}
