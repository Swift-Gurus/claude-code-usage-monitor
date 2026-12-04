import Foundation

/**
 solid-name: PIDTimeline
 solid-category: model
 solid-description: The latest and previous entries of one process with its period baselines, session ID, model history and subagent stats.
   Resolves its entry for a period, detects exact duplicates and absorbs another timeline of the same session.
 */
struct PIDTimeline {
    private(set) var latest: DatEntry
    private(set) var previous: DatEntry?
    private(set) var baselines = PeriodBaselines()
    var sessionID: String?
    var history: [ModelTransition] = []
    var subagents: [String: SourceModelStats] = [:]

    init(first entry: DatEntry, boundaries: PeriodBoundaries) {
        latest = entry
        baselines.record(entry, boundaries: boundaries)
    }

    /// Entries must be appended in day order. The entry becomes the baseline of every period that starts after its day.
    mutating func append(_ entry: DatEntry, boundaries: PeriodBoundaries) {
        previous = latest
        baselines.record(entry, boundaries: boundaries)
        latest = entry
    }

    /// The entry counted for a period, incremental when the session spans from before the period start.
    func entry(in period: UsagePeriod, boundaries: PeriodBoundaries) -> DatEntry? {
        guard period.contains(latest.day, in: boundaries) else {
            return nil
        }
        guard let baseline = baselines.entry(for: period) else {
            return latest
        }
        return latest.incremental(from: baseline)
    }

    func contribution(of entry: DatEntry) -> UsageContribution {
        UsageContribution(entry: entry, history: history, subagents: subagents)
    }

    /// Whether this timeline is the better one to keep over `other` when both are duplicates.
    func isPreferred(over other: Self) -> Bool {
        let otherWins = (other.previous != nil && previous == nil) || (other.sessionID != nil && sessionID == nil)
        return !otherWins
    }

    /// Takes over the earliest previous entry and baselines of a loser from the same session, and its data when missing here.
    mutating func absorb(_ loser: Self) {
        // The previous for the session is the earliest entry across all PIDs
        let candidates = [previous, loser.previous, loser.latest].compactMap(\.self)
        if let earliest = candidates.min(by: { $0.day < $1.day }), earliest.day < latest.day {
            previous = earliest
        }
        baselines.adoptEarlier(from: loser.baselines)
        // Prefer the winner's subagent/model-history data but keep the loser's if the winner has none
        if history.isEmpty {
            history = loser.history
        }
        if subagents.isEmpty {
            subagents = loser.subagents
        }
    }
}
