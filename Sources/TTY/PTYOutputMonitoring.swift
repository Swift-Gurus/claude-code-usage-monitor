import Foundation

/**
 solid-name: PTYOutputMonitoring
 solid-category: abstraction
 solid-description: Contract for watching the output of a pseudo terminal and reporting activity on the main queue. The returned source is
   cancelled to stop watching.
 */
protocol PTYOutputMonitoring {
    func startMonitoring(fd: Int32, onActivity: @escaping () -> Void) -> DispatchSourceRead
}
