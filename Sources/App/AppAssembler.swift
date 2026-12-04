import ClaudeUsageBarLib
import SwiftUI

/// Constructs and wires together the app's dependency graph. `AppDelegate` is
/// framework-instantiated with a no-argument init, so this is where dependency
/// construction happens instead.
struct AppAssembler {
    @MainActor
    func assemble() -> AppDependencies {
        let settings = AppSettings()
        StatuslineInstallerFactory().makeInstaller().installAll(accounts: settings.accounts)

        let logger = FileDebugLogger()
        logger.isEnabled = true
        let sessionManager = SessionManager(logger: logger)

        let dataLayer = DataLayerAssembler().assemble(settings: settings)
        let uiController = StatusBarAssembler().assemble(settings: settings, dataLayer: dataLayer, sessionManager: sessionManager)
        let refreshTitle = TitleRefreshFactory().makeRefresh(
            settings: settings,
            dataStore: dataLayer.dataStore,
            uiController: uiController
        )
        let settingsObserver = SettingsObserverFactory().makeObserver(
            settings: settings,
            refreshCoordinator: dataLayer.refreshCoordinator,
            refreshTitle: refreshTitle
        )

        return AppDependencies(
            settings: settings,
            refreshCoordinator: dataLayer.refreshCoordinator,
            uiController: uiController,
            settingsObserver: settingsObserver,
            refreshTitle: refreshTitle
        )
    }
}
