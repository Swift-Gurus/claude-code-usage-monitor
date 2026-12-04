import Foundation

/**
 solid-name: ReloadGate
 solid-category: service
 solid-description: Remembers whether a reload is already queued. It is only used from the main thread, which acquires and releases it.
 */
final class ReloadGate: ReloadGating {
    private var isQueued = false

    func tryAcquire() -> Bool {
        guard !isQueued else {
            return false
        }
        isQueued = true
        return true
    }

    func release() {
        isQueued = false
    }
}
