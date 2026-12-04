@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Subagent detail parsing")
struct SubagentDetailParsingTests {
    private let sut = ClaudeTranscriptSUT()
    private let lines = TranscriptLineBuilder()

    @Test("Empty directory returns empty array")
    func parseDetailsEmptyDir() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }

        #expect(sut.parseSubagentDetails(in: dir.url).isEmpty)
    }

    @Test("Returns one entry per file with correct model and cost")
    func parseDetailsSingleFile() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: "agent-abc123", lines: [
            lines.assistant(AssistantLine(msgID: "m1", model: "claude-opus-4-6", input: 1_000_000, output: 1_000_000))
        ])

        let details = sut.parseSubagentDetails(in: dir.url)

        #expect(details.count == 1)
        #expect(details[0].agentID == "agent-abc123")
        #expect(details[0].model == "Opus 4.6")
        #expect(abs(details[0].cost - 30.0) < 0.01)
    }

    @Test("lastInputTokens reflects last message")
    func parseDetailsLastInputTokens() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: "agent-x", lines: [
            lines.assistant(AssistantLine(msgID: "m1", model: "claude-sonnet-4-6", input: 10_000, output: 500)),
            lines.assistant(AssistantLine(
                msgID: "m2",
                model: "claude-sonnet-4-6",
                input: 50_000,
                output: 1_000,
                cacheWrite: 5_000,
                cacheRead: 20_000
            ))
        ])

        let details = sut.parseSubagentDetails(in: dir.url)

        // lastInputTokens = input + cacheWrite + cacheRead of last message = 50k + 5k + 20k = 75k
        #expect(details.count == 1)
        #expect(details[0].lastInputTokens == 75_000)
    }

    @Test("Multiple files are sorted by cost descending")
    func parseDetailsMultipleFiles() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: "agent-cheap", lines: [
            lines.assistant(AssistantLine(msgID: "m1", model: "claude-haiku-4-5-20251001", input: 100_000, output: 10_000))
        ])
        try dir.writeTranscript(named: "agent-expensive", lines: [
            lines.assistant(AssistantLine(msgID: "m2", model: "claude-opus-4-6", input: 1_000_000, output: 1_000_000))
        ])

        let details = sut.parseSubagentDetails(in: dir.url)

        #expect(details.map(\.model) == ["Opus 4.6", "Haiku 4.5"])
    }
}
