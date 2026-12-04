import ClaudeUsageBarLib

/**
 solid-name: TitleRefreshFactory
 solid-category: factory
 solid-description: Builds the action that formats the status item title from the current usage data and agents and shows it on the controller.
 */
struct TitleRefreshFactory {
    @MainActor
    func makeRefresh(settings: AppSettings, dataStore: RefreshDataStore, uiController: AnyStatusBarController) -> () -> Void {
        {
            uiController.updateTitle(
                StatusItemTitleFormatter(settings: settings, usageData: dataStore.usageData, agentTracker: dataStore.agentTracker).title
            )
        }
    }
}
