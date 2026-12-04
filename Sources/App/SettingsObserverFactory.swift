import ClaudeUsageBarLib

/**
 solid-name: SettingsObserverFactory
 solid-category: factory
 solid-description: Builds the settings observer that refreshes the title when the status bar period changes and refreshes data when accounts change.
 */
struct SettingsObserverFactory {
    @MainActor
    func makeObserver(
        settings: AppSettings,
        refreshCoordinator: DataRefreshCoordinator,
        refreshTitle: @escaping () -> Void
    ) -> SettingsObserver {
        SettingsObserver(
            periodObservation: RepeatingObservation(read: { settings.statusBarPeriod }, onChange: { _ in refreshTitle() }),
            accountsObservation: RepeatingObservation(read: { settings.accounts }, onChange: { accounts in
                refreshCoordinator.updateAccounts(accounts)
                refreshCoordinator.scheduleRefresh(completion: refreshTitle)
            })
        )
    }
}
