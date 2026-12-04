import Foundation

/**
 solid-name: PTYWriting
 solid-category: abstraction
 solid-description: Contract for writing bytes to a pseudo terminal file descriptor and reporting how many were written.
 */
protocol PTYWriting {
    @discardableResult
    func write(_ data: Data, to fd: Int32) -> Int
}
