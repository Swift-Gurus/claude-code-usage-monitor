import Foundation

/**
 solid-name: UsageStatsSnapshot
 solid-category: model
 solid-description: Computed day, week and month totals plus the per-account breakdown of one usage reload.
 */
struct UsageStatsSnapshot {
    var day = PeriodStats()
    var week = PeriodStats()
    var month = PeriodStats()
    var byAccount: [UUID: AccountPeriodStats] = [:]
}
