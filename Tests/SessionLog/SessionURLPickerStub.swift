@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: SessionURLPickerStub
 solid-category: test-double
 solid-description: Returns a fixed picked URL.
 */
struct SessionURLPickerStub: SessionURLPicking {
    let url: URL?

    func pickSessionURL() -> URL? {
        url
    }
}
