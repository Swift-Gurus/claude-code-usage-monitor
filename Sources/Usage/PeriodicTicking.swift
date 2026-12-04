import Foundation

/**
 solid-name: PeriodicTicking
 solid-category: abstraction
 solid-description: Contract for a repeating tick that can be started and stopped.
 */
protocol PeriodicTicking {
    func start()
    func stop()
}
