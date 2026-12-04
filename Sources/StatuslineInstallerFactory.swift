import Foundation

/**
 solid-name: StatuslineInstallerFactory
 solid-category: factory
 solid-description: Creates the statusline installer and its installation checker from the script locator, markers, snippet and bundled script.
 */
public struct StatuslineInstallerFactory {
    public init() {}

    public func makeInstaller() -> StatuslineInstaller {
        let markers = StatuslineMarkers()
        let locator = StatuslineScriptLocator()
        let status = StatuslineInstallationStatus(locator: locator, markers: markers)
        let snippet = StatuslineTrackingSnippet()
        let placer = StatuslineInputLinePlacer()
        return StatuslineInstaller(
            installationChecker: status,
            upgradeChecker: status,
            scriptLocator: locator,
            upgrader: StatuslineTrackingUpgrader(markers: markers, snippet: snippet, placer: placer),
            injector: StatuslineTrackingInjector(markers: markers, snippet: snippet, placer: placer),
            freshInstaller: StatuslineFreshInstaller(
                scriptWriter: StatuslineBundledScriptWriter(bundle: Bundle.module, fileManager: FileManager.default),
                settingsRegistrar: StatuslineSettingsRegistrar(fileManager: FileManager.default)
            ),
            fileManager: FileManager.default
        )
    }

    func makeInstallationChecker() -> StatuslineInstallationChecking {
        StatuslineInstallationStatus(locator: StatuslineScriptLocator(), markers: StatuslineMarkers())
    }
}
