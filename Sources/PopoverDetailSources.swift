/// Non-empty (CLI/Commander) sources for a period's cost breakdown, filtered to those
/// with actual activity.
struct PopoverDetailSources {
    let stats: PeriodStats

    var items: [PopoverNamedSource] {
        [
            PopoverNamedSource(name: "CLI", icon: "terminal", source: stats.cli),
            PopoverNamedSource(name: "Commander", icon: "app.connected.to.app.below.fill", source: stats.commander)
        ]
        .filter { $0.source.total.cost > 0 || $0.source.total.linesAdded > 0 }
    }
}
