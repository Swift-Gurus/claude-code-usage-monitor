import Darwin
import Foundation

/**
 solid-name: PTYWriter
 solid-category: service
 solid-description: Writes bytes to a file descriptor with the POSIX write call.
 */
struct PTYWriter: PTYWriting {
    @discardableResult
    func write(_ data: Data, to fd: Int32) -> Int {
        data.withUnsafeBytes { buffer in
            buffer.baseAddress.map { Darwin.write(fd, $0, buffer.count) } ?? -1
        }
    }
}
