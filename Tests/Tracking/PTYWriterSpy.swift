@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: PTYWriterSpy
 solid-category: test-double
 solid-description: Records the bytes written to a terminal descriptor instead of writing them.
 */
final class PTYWriterSpy: PTYWriting {
    private(set) var writes: [Data] = []
    private(set) var descriptors: [Int32] = []

    func write(_ data: Data, to fd: Int32) -> Int {
        writes.append(data)
        descriptors.append(fd)
        return data.count
    }
}
