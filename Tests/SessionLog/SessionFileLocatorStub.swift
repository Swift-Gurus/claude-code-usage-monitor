@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: SessionFileLocatorStub
 solid-category: test-double
 solid-description: Locates a fixed session file for any URL.
 */
struct SessionFileLocatorStub: SessionFileLocating {
    let file: URL?

    func locateSessionFile(at _: URL) -> URL? {
        file
    }
}
