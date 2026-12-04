/**
 solid-name: LogViewLifecycle
 solid-category: utility
 solid-stack: [structured-concurrency]
 solid-description: Reloads the log on terminal activity and on a two second poll while the viewer is visible.
 */
final class LogViewLifecycle: LogViewLifecycleRunning {
    private var activityTask: Task<Void, Never>?

    func run(bridge: TTYBridge?, reload: @escaping @Sendable () async -> Void) async {
        // 7. managing TTYBridge lifecycle
        if let bridge {
            bridge.onActivity = { [weak self] in
                self?.activityTask?.cancel()
                self?.activityTask = Task { await reload() }
            }
        }
        await reload()
        await poll(interval: .seconds(2)) {
            await reload()
        }
    }

    deinit {
        activityTask?.cancel()
    }
}
