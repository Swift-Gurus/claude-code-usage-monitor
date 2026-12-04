@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: JSONLHeaderReaderStub
 solid-category: test-double
 solid-description: Supplies fixed header records regardless of the requested file.
 */
struct JSONLHeaderReaderStub: JSONLHeaderReading {
    let records: [[String: Any]]

    func readHeaderRecords(at _: URL) -> [[String: Any]] {
        records
    }
}
