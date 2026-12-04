import Foundation

/**
 solid-name: UsageMonitor
 solid-category: service
 solid-description: Keeps a directory watcher on the accounts' usage directories and a periodic ticker running, and re-points the watcher when
   the accounts change.
 */
public final class UsageMonitor {
    private let watcher: DirectoryWatching
    private let ticker: PeriodicTicking
    private var watchedPaths: [String]

    init(accounts: [Account], watcher: DirectoryWatching, ticker: PeriodicTicking) {
        self.watcher = watcher
        self.ticker = ticker
        watchedPaths = accounts.map(\.usageDir.path)
        watcher.watch(paths: watchedPaths)
        ticker.start()
    }

    /// Update watched paths when accounts change. Recreates the FSEvents stream.
    public func updateAccounts(_ accounts: [Account]) {
        let newPaths = accounts.map(\.usageDir.path)
        guard newPaths != watchedPaths else {
            return
        }
        watchedPaths = newPaths
        watcher.watch(paths: newPaths)
    }

    deinit {
        watcher.stopWatching()
        ticker.stop()
    }
}
