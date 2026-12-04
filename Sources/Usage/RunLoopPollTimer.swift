import Foundation

/**
 solid-name: RunLoopPollTimer
 solid-category: service
 solid-description: Fires a repeating run loop timer for sessions that do not write to the usage directories (Commander and pipe-mode), reporting
   each tick on the next main run loop iteration to avoid re-entrant layout cycles.
 */
final class RunLoopPollTimer: PeriodicTicking {
    private var timer: Timer?
    private let interval: TimeInterval
    private let onTick: () -> Void

    init(interval: TimeInterval, onTick: @escaping () -> Void) {
        self.interval = interval
        self.onTick = onTick
    }

    func start() {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [onTick] _ in
            // Defer to next run loop iteration to avoid re-entrant layout cycles
            DispatchQueue.main.async {
                onTick()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    deinit {
        stop()
    }
}
