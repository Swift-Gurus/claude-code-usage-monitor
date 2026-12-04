@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Subagent directory costs")
struct SubagentDirectoryCostTests {
    private let sut = ClaudeTranscriptSUT()
    private let lines = TranscriptLineBuilder()

    @Test("Empty directory returns empty map")
    func emptySubagentsDir() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }

        #expect(sut.parseSubagents(in: dir.url).isEmpty)
    }

    @Test("Single subagent file — correct per-model cost")
    func singleSubagentFile() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        // 1M input + 1M output on Opus: $5 + $25 = $30
        try dir.writeTranscript(named: "agent-abc", lines: [opusLine(msgID: "msg1")])

        let result = sut.parseSubagents(in: dir.url)

        #expect(result.keys.count == 1)
        #expect(abs((result["Opus 4.6"]?.cost ?? 0) - 30.0) < 0.01)
    }

    @Test("Multiple subagent files — costs aggregated per model")
    func multipleSubagentFiles() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: "agent-1", lines: [opusLine(msgID: "m1")])
        try dir.writeTranscript(named: "agent-2", lines: [
            lines.assistant(AssistantLine(msgID: "m2", model: "claude-sonnet-4-6", input: 1_000_000, output: 1_000_000))
        ])
        try dir.writeTranscript(named: "agent-3", lines: [opusLine(msgID: "m3")])

        let result = sut.parseSubagents(in: dir.url)

        #expect(result.keys.count == 2)
        #expect(abs((result["Opus 4.6"]?.cost ?? 0) - 60.0) < 0.01)
        #expect(abs((result["Sonnet 4.6"]?.cost ?? 0) - 18.0) < 0.01)
    }

    @Test("Duplicate message IDs — last entry wins (no double counting)")
    func duplicateMessageIDs() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        // Same message ID twice (streaming partial + final) — should count once
        try dir.writeTranscript(named: "agent-x", lines: [
            lines.assistant(AssistantLine(msgID: "msg1", model: "claude-sonnet-4-6", input: 100, output: 50)),
            lines.assistant(AssistantLine(msgID: "msg1", model: "claude-sonnet-4-6", input: 200, output: 100))
        ])

        let result = sut.parseSubagents(in: dir.url)

        let expected = 200.0 * 3.0 / 1_000_000 + 100.0 * 15.0 / 1_000_000
        #expect(abs((result["Sonnet 4.6"]?.cost ?? 0) - expected) < 0.001)
    }

    @Test("Non-jsonl files are ignored")
    func nonJsonlFilesIgnored() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeText(named: "readme.txt", content: "some data")
        try dir.writeTranscript(named: "agent-1", lines: [
            lines.assistant(AssistantLine(msgID: "m1", model: "claude-haiku-4-5-20251001", input: 1_000_000, output: 1_000_000))
        ])

        let result = sut.parseSubagents(in: dir.url)

        #expect(result.keys.count == 1)
        #expect(result["Haiku 4.5"] != nil)
    }

    private func opusLine(msgID: String) -> String {
        lines.assistant(AssistantLine(msgID: msgID, model: "claude-opus-4-6", input: 1_000_000, output: 1_000_000))
    }
}
