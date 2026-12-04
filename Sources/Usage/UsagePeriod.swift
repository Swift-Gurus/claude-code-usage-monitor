import Foundation

/**
 solid-name: UsagePeriod
 solid-category: model
 solid-description: A rollup period (day, week or month) that knows its start boundary, which days it covers and where its totals are stored.
 */
enum UsagePeriod: CaseIterable {
    case day
    case month
    case week

    var snapshotPath: WritableKeyPath<UsageStatsSnapshot, PeriodStats> {
        switch self {
        case .day:
            \.day

        case .month:
            \.month

        case .week:
            \.week
        }
    }

    var accountPath: WritableKeyPath<AccountPeriodStats, PeriodStats> {
        switch self {
        case .day:
            \.day

        case .month:
            \.month

        case .week:
            \.week
        }
    }

    func start(in boundaries: PeriodBoundaries) -> Date {
        switch self {
        case .day:
            boundaries.today

        case .month:
            boundaries.monthStart

        case .week:
            boundaries.weekStart
        }
    }

    /// Whether an entry of `day` counts toward this period. Today only covers the current day itself.
    func contains(_ day: Date, in boundaries: PeriodBoundaries) -> Bool {
        self == .day ? day == boundaries.today : day >= start(in: boundaries)
    }

    /// Whether `day` lies before the period starts, making its entry a baseline for the period.
    func precedes(_ day: Date, in boundaries: PeriodBoundaries) -> Bool {
        day < start(in: boundaries)
    }
}
