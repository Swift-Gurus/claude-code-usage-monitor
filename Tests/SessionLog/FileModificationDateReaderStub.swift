@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: FileModificationDateReaderStub
 solid-category: test-double
 solid-description: Supplies a fixed modification date for any file.
 */
struct FileModificationDateReaderStub: FileModificationDateReading {
    let date: Date?

    func modificationDate(of _: URL) -> Date? {
        date
    }
}
