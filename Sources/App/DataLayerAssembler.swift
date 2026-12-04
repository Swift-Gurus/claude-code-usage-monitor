import ClaudeUsageBarLib

/**
 solid-name: DataLayerAssembler
 solid-category: factory
 solid-description: Assembles the data layer of the app from its usage data, agent tracker, file refresher and the monitor that triggers refreshes.
 */
struct DataLayerAssembler {
    @MainActor
    func assemble(settings: AppSettings) -> DataLayer {
        let dataStore = RefreshDataStore(
            usageData: UsageDataFactory().makeUsageData(accounts: settings.accounts),
            agentTracker: AgentTrackerFactory().makeTracker(accounts: settings.accounts),
            fileRefresher: DefaultFileRefresher(commanderSupport: CommanderSupportFactory().makeDefault())
        )
        let refreshCoordinator = DataRefreshCoordinator(dataStore: dataStore, debouncer: RefreshDebouncer()) { onTick in
            UsageMonitorFactory().makeMonitor(accounts: settings.accounts, onChange: onTick)
        }
        return DataLayer(dataStore: dataStore, refreshCoordinator: refreshCoordinator)
    }
}
