import Foundation

/**
 solid-name: PTYOpening
 solid-category: abstraction
 solid-description: Contract for opening a pseudo terminal channel, or nothing when the system refuses.
 */
protocol PTYOpening {
    func openChannel() -> PTYChannel?
}
