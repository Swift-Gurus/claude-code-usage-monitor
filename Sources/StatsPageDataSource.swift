import Foundation

/**
 solid-name: StatsPageDataSource
 solid-category: viewmodel
 solid-stack: [structured-concurrency]
 solid-description: Provides session statistics aggregated by time period.
 */
@Observable
@MainActor
final class StatsPageDataSource: StatsPageState, StatsPageActions {
    private(set) var isLoading = false
    private(set) var day = SessionStats()
    private(set) var week = SessionStats()
    private(set) var month = SessionStats()

    private let accounts: [Account]
    private let pipeline: StatsReloadPipeline
    private let boundariesProvider: PeriodBoundariesProviding
    private let runner: ReloadTaskRunning
    private var lastLoadedAt: Date?

    init(
        accounts: [Account],
        pipeline: StatsReloadPipeline,
        boundariesProvider: PeriodBoundariesProviding,
        runner: ReloadTaskRunning
    ) {
        self.accounts = accounts
        self.pipeline = pipeline
        self.boundariesProvider = boundariesProvider
        self.runner = runner
    }

    func reload() {
        guard !isLoading else {
            return
        }
        if let lastLoadedAt, Date().timeIntervalSince(lastLoadedAt) < 60 {
            return
        }
        isLoading = true
        let accountsSnapshot = accounts
        let loader = pipeline
        let boundaries = boundariesProvider.boundaries(now: Date())

        runner.run { [weak self] in
            let rollup = await loader.load(accounts: accountsSnapshot, boundaries: boundaries)
            await self?.updateStats(day: rollup.day, week: rollup.week, month: rollup.month)
        }
    }

    @MainActor
    private func updateStats(day: SessionStats, week: SessionStats, month: SessionStats) {
        self.day = day
        self.week = week
        self.month = month
        lastLoadedAt = Date()
        isLoading = false
    }
}
