@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: SessionUsageParserStub
 solid-category: test-double
 solid-description: Supplies a fixed session usage for any transcript.
 */
struct SessionUsageParserStub: JSONLSessionParsing {
    let usage: SessionUsage?

    func parseSession(at _: URL, sessionID _: String, workingDir _: String) -> SessionUsage? {
        usage
    }
}
