import Foundation

/**
 solid-name: UsageMonitorFactory
 solid-category: factory
 solid-description: Builds a UsageMonitor with an FSEvents directory watcher and a 5 second poll timer that both report to the same change
   handler. The composition root uses it instead of constructing monitor collaborators.
 */
public struct UsageMonitorFactory {
    public init() {}

    public func makeMonitor(accounts: [Account], onChange: @escaping () -> Void) -> UsageMonitor {
        UsageMonitor(
            accounts: accounts,
            watcher: DirectoryCreatingWatcher(base: FSEventDirectoryWatcher(onChange: onChange), fileSystem: FileManager.default),
            ticker: RunLoopPollTimer(interval: 5, onTick: onChange)
        )
    }
}
