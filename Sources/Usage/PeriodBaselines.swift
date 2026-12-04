import Foundation

/**
 solid-name: PeriodBaselines
 solid-category: model
 solid-description: The last entry of a process before each period start, used to turn cumulative cost into incremental period cost.
 */
struct PeriodBaselines {
    private var entries: [UsagePeriod: DatEntry] = [:]

    func entry(for period: UsagePeriod) -> DatEntry? {
        entries[period]
    }

    /// Records the entry as the baseline of every period that starts after its day.
    mutating func record(_ entry: DatEntry, boundaries: PeriodBoundaries) {
        for period in UsagePeriod.allCases where period.precedes(entry.day, in: boundaries) {
            entries[period] = entry
        }
    }

    /// Keeps, per period, whichever baseline lies on the earlier day.
    mutating func adoptEarlier(from other: Self) {
        for (period, otherEntry) in other.entries {
            if let own = entries[period], own.day <= otherEntry.day {
                continue
            }
            entries[period] = otherEntry
        }
    }
}
