@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexWorkingDirCollectorStub
 solid-category: test-double
 solid-description: Supplies a fixed Codex session working directory to resolver tests.
 */
struct CodexWorkingDirCollectorStub: SessionWorkingDirCollecting {
    func collect(under _: URL, since _: Date) -> [String: String] {
        ["session-1": "/tmp/project"]
    }
}
