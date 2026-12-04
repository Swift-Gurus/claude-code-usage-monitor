@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: SessionFormatDetectorStub
 solid-category: test-double
 solid-description: Detects a fixed format for any file.
 */
struct SessionFormatDetectorStub: SessionFormatDetecting {
    let format: StatsSessionFile.Format?

    func detectFormat(of _: URL) -> StatsSessionFile.Format? {
        format
    }
}
