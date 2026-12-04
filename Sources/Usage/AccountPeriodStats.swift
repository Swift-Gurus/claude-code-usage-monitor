import Foundation

/**
 solid-name: AccountPeriodStats
 solid-category: model
 solid-description: Per-account period stats (day, week, month) plus daily cost history for burn rate.
 */
public struct AccountPeriodStats {
    public var day = PeriodStats()
    public var week = PeriodStats()
    public var month = PeriodStats()
    /// Daily cost within the current month, keyed by day-of-month (1-31).
    public var dailyCosts: [Int: Double] = [:]
}
