@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: ClaudeSessionAgentBuilderSUT
 solid-category: test-fixture
 solid-description: Prepares a Claude session agent builder with stubbed collaborators and a standard file layout.
 */
struct ClaudeSessionAgentBuilderSUT {
    let claudeDir = "/tmp/sessions-home/.claude"
    let cwd = "/Users/me/proj"
    let sessionID = "abc-123"
    let modified = Date(timeIntervalSince1970: 1_700_000_000)
    let pid = 3_000_042

    var sessionFile: URL {
        URL(fileURLWithPath: claudeDir)
            .appendingPathComponent("projects")
            .appendingPathComponent(SessionPathEncoderAdapter().encodeProjectPath(cwd))
            .appendingPathComponent("\(sessionID).jsonl")
    }

    var standardRecords: [[String: Any]] {
        [
            ["type": "mode"],
            ["type": "user", "cwd": cwd, "sessionId": sessionID],
            ["type": "assistant", "cwd": cwd, "message": ["model": "claude-opus-4"]]
        ]
    }

    func makeBuilder() -> ClaudeSessionAgentBuilder {
        makeBuilder(records: standardRecords, accounts: [])
    }

    func makeBuilder(records: [[String: Any]]) -> ClaudeSessionAgentBuilder {
        makeBuilder(records: records, accounts: [])
    }

    func makeBuilder(accounts: [Account]) -> ClaudeSessionAgentBuilder {
        makeBuilder(records: standardRecords, accounts: accounts)
    }

    private func makeBuilder(records: [[String: Any]], accounts: [Account]) -> ClaudeSessionAgentBuilder {
        ClaudeSessionAgentBuilder(
            headerReader: JSONLHeaderReaderStub(records: records),
            pathEncoder: SessionPathEncoderAdapter(),
            accountMatcher: ClaudeDirAccountMatcher(accounts: accounts),
            pidGenerator: SyntheticPIDGeneratorStub(pid: pid),
            modificationDates: FileModificationDateReaderStub(date: modified)
        )
    }
}
