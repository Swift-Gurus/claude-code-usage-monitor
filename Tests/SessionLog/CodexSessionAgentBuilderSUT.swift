@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexSessionAgentBuilderSUT
 solid-category: test-fixture
 solid-description: Prepares a Codex session agent builder with stubbed header records and repository.
 */
struct CodexSessionAgentBuilderSUT {
    let codexHome = "/tmp/codex-home/.codex"
    let threadID = "thread-42"
    let identity = CodexAccountIdentity()
    let now = Date(timeIntervalSince1970: 5_000)

    var rolloutFile: URL {
        URL(fileURLWithPath: codexHome + "/sessions/2026/01/02/rollout-2026-01-02T03-04-05-\(threadID).jsonl")
    }

    var session: CodexSession {
        CodexSession(
            threadID: threadID,
            title: "Title",
            cwd: "/Users/me/proj",
            model: "gpt-x",
            updatedAt: Date(timeIntervalSince1970: 2_000),
            startedAt: Date(timeIntervalSince1970: 1_000),
            totalTokens: 10,
            currentContextTokens: 5,
            contextWindow: 100,
            rateLimits: nil
        )
    }

    var metaRecords: [[String: Any]] {
        [["type": "session_meta", "payload": ["id": threadID, "cwd": "/Users/me/proj"]]]
    }

    func makeBuilder() -> CodexSessionAgentBuilder {
        makeBuilder(records: metaRecords, session: session)
    }

    func makeBuilder(records: [[String: Any]]) -> CodexSessionAgentBuilder {
        makeBuilder(records: records, session: session)
    }

    func makeBuilderWithoutSession() -> CodexSessionAgentBuilder {
        makeBuilder(records: metaRecords, session: nil)
    }

    private func makeBuilder(records: [[String: Any]], session: CodexSession?) -> CodexSessionAgentBuilder {
        CodexSessionAgentBuilder(
            headerReader: JSONLHeaderReaderStub(records: records),
            inspectorMaker: CodexSessionInspectorMakerStub(storedSession: session, acceptedNow: now),
            agentMaker: CodexHomeAgentMaker(identity: identity, pidGenerator: SyntheticPIDGeneratorStub(pid: 2_000_001)),
            dateProvider: CurrentDateProviderStub(date: now)
        )
    }
}
