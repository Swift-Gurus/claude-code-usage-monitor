/**
 solid-name: LogViewLifecycleRunning
 solid-category: abstraction
 solid-description: Contract for running the reload cycle of a visible log viewer.
 */
protocol LogViewLifecycleRunning {
    func run(bridge: TTYBridge?, reload: @escaping @Sendable () async -> Void) async
}
