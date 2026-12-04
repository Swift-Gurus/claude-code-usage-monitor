import Foundation

/**
 solid-name: ReloadGating
 solid-category: abstraction
 solid-description: Contract for allowing only one reload to be in flight, so reload requests do not pile up.
 */
protocol ReloadGating {
    func tryAcquire() -> Bool
    func release()
}
