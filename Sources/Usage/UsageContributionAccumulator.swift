import Foundation

/**
 solid-name: UsageContributionAccumulator
 solid-category: service
 solid-description: Adds a usage contribution into period stats, updating totals, subagent models, main-session models and projects while
   keeping subagent cost out of the main-session buckets.
 */
struct UsageContributionAccumulator {
    private let breakdownCalculator: ModelBreakdownCalculator

    init(breakdownCalculator: ModelBreakdownCalculator) {
        self.breakdownCalculator = breakdownCalculator
    }

    func accumulate(_ contribution: UsageContribution, into period: inout PeriodStats) {
        let entry = contribution.entry
        period.cost += entry.cost
        period.linesAdded += entry.linesAdded
        period.linesRemoved += entry.linesRemoved

        if entry.source == .commander {
            accumulate(contribution, into: &period.commander)
        } else {
            accumulate(contribution, into: &period.cli)
        }
    }

    private func accumulate(_ contribution: UsageContribution, into source: inout SourceStats) {
        let entry = contribution.entry
        source.total.merge(entry.stats)

        // Compute subagent totals first — .dat cost already includes subagent costs,
        // so we must subtract them before distributing across main-session models
        // and per-project main stats to avoid double-counting.
        var subagentTotal = SourceModelStats()
        for (model, stats) in contribution.subagents {
            source.subagentsByModel[model, default: SourceModelStats()].merge(stats)
            subagentTotal.merge(stats)
        }

        // Main-session cost/lines excluding subagent contribution
        let main = SourceModelStats(
            cost: max(0, entry.cost - subagentTotal.cost),
            linesAdded: max(0, entry.linesAdded - subagentTotal.linesAdded),
            linesRemoved: max(0, entry.linesRemoved - subagentTotal.linesRemoved)
        )

        // Distribute main-session cost across models using transition history if available
        if contribution.history.count > 1 {
            let breakdown = breakdownCalculator.breakdown(
                history: contribution.history,
                absoluteCost: entry.absoluteCost - subagentTotal.cost,
                main: main
            )
            for (model, stats) in breakdown {
                source.byModel[model, default: SourceModelStats()].merge(stats)
            }
        } else if !entry.model.isEmpty {
            source.byModel[entry.model, default: SourceModelStats()].merge(main)
        }

        // Aggregate by project — main stats exclude subagent costs to avoid double-counting
        if !entry.project.isEmpty {
            source.byProject[entry.project, default: ProjectStats()].main.merge(main)
            source.byProject[entry.project, default: ProjectStats()].subagents.merge(subagentTotal)
        }
    }
}
