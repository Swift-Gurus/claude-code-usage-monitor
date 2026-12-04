import Foundation

/**
 solid-name: ModelBreakdownCalculator
 solid-category: service
 solid-description: Splits a session's main cost and lines across models using its model transition history, attributing untracked cost to
   the first model and scaling midnight-spanning sessions to their incremental cost.
 */
struct ModelBreakdownCalculator {
    /// Compute per-model cost/lines from transition history.
    /// - `absoluteCost`: the raw cumulative .dat value (always absolute)
    /// - `main`: the entry's period cost and lines (cost may be incremental after midnight dedup)
    /// History entries record absolute cumulative costs at each model switch.
    func breakdown(history: [ModelTransition], absoluteCost: Double, main: SourceModelStats) -> [String: SourceModelStats] {
        var rawByModel = segments(history: history, absoluteCost: absoluteCost, main: main)

        // For same-day sessions (no midnight dedup), the cost before .models tracking
        // started is untracked. Attribute it to the first model in the history.
        // Midnight-spanning sessions (periodCost < absoluteCost): the pre-tracking
        // cost represents yesterday's usage — don't re-attribute it; scale will correct.
        let isSameDay = abs(main.cost - absoluteCost) < 0.001
        let rawTotal = rawByModel.values.reduce(0.0) { $0 + $1.cost }
        if isSameDay {
            let untrackedCost = absoluteCost - rawTotal
            if untrackedCost > 0.001 {
                rawByModel[history[0].model, default: SourceModelStats()].cost += untrackedCost
            }
            // No scaling needed — all cost is now accounted for
            return rawByModel
        }

        // Midnight-spanning: scale proportionally to the incremental periodCost
        guard rawTotal > 0 else {
            return rawByModel
        }
        let scale = main.cost / rawTotal
        return rawByModel.mapValues { stats in
            SourceModelStats(cost: stats.cost * scale, linesAdded: stats.linesAdded, linesRemoved: stats.linesRemoved)
        }
    }

    private func segments(history: [ModelTransition], absoluteCost: Double, main: SourceModelStats) -> [String: SourceModelStats] {
        var rawByModel: [String: SourceModelStats] = [:]
        let baseLA = history[0].linesAdded
        let baseLR = history[0].linesRemoved

        for (index, current) in history.enumerated() {
            let next = index + 1 < history.count ? history[index + 1] : nil
            let nextCost = next?.cost ?? absoluteCost
            let nextLA = next?.linesAdded ?? baseLA + main.linesAdded
            let nextLR = next?.linesRemoved ?? baseLR + main.linesRemoved
            rawByModel[current.model, default: SourceModelStats()].merge(SourceModelStats(
                cost: max(0, nextCost - current.cost),
                linesAdded: max(0, nextLA - current.linesAdded),
                linesRemoved: max(0, nextLR - current.linesRemoved)
            ))
        }
        return rawByModel
    }
}
