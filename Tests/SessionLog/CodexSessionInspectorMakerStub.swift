@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexSessionInspectorMakerStub
 solid-category: test-double
 solid-description: Creates inspector stubs that return a fixed Codex session.
 */
struct CodexSessionInspectorMakerStub: CodexSessionInspectorMaking {
    let storedSession: CodexSession?
    let acceptedNow: Date

    func makeInspector(paths: CodexPaths) -> CodexSessionInspecting {
        CodexSessionInspectorStub(homePath: paths.homePath, storedSession: storedSession, acceptedNow: acceptedNow)
    }
}
