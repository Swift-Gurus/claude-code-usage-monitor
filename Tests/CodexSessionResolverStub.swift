@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexSessionResolverStub
 solid-category: test-double
 solid-description: Supplies a fixed Claude session file to resolver tests.
 */
struct CodexSessionResolverStub: StatsSessionResolving {
    let url: URL

    func resolveSessionFiles(sessionID _: String, workingDir _: String, projectsDir _: URL) -> [URL] {
        [url]
    }
}
