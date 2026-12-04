@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Subagent meta parsing")
struct SubagentMetaParsingTests {
    private let sut = ClaudeTranscriptSUT()
    private let lines = TranscriptLineBuilder()

    @Test("Agent calls are linked to the agent ID found in text list results")
    func linksTextListResults() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeParent(lines: [
            lines.agentCall(toolID: "toolu_1", description: "Explore UI", subagentType: "Explore"),
            lines.agentResultWithTextList(toolUseID: "toolu_1", agentID: "abc123def456")
        ])

        let meta = sut.parseSubagentMeta(
            sessionID: fixture.sessionID,
            workingDir: fixture.workingDir,
            projectsDir: fixture.projectsDir
        )

        #expect(meta.count == 1)
        #expect(meta["agent-abc123def456"]?.description == "Explore UI")
        #expect(meta["agent-abc123def456"]?.subagentType == "Explore")
    }

    @Test("Plain string results are linked too")
    func linksStringResults() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeParent(lines: [
            lines.agentCall(toolID: "toolu_2", description: "Review", subagentType: "reviewer"),
            lines.agentResultWithText(toolUseID: "toolu_2", agentID: "0a1b2c")
        ])

        let meta = sut.parseSubagentMeta(
            sessionID: fixture.sessionID,
            workingDir: fixture.workingDir,
            projectsDir: fixture.projectsDir
        )

        #expect(meta["agent-0a1b2c"]?.description == "Review")
    }

    @Test("Results of non Agent tools and unknown calls are ignored")
    func ignoresOtherTools() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeParent(lines: [
            lines.assistant(AssistantLine(msgID: "m1", output: 1, content: [lines.toolUse(id: "toolu_3", name: "Bash")])),
            lines.agentResultWithText(toolUseID: "toolu_3", agentID: "ffee"),
            lines.agentResultWithText(toolUseID: "unknown", agentID: "aabb")
        ])

        let meta = sut.parseSubagentMeta(
            sessionID: fixture.sessionID,
            workingDir: fixture.workingDir,
            projectsDir: fixture.projectsDir
        )

        #expect(meta.isEmpty)
    }

    @Test("Missing transcript yields no meta")
    func missingTranscript() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }

        let meta = sut.parseSubagentMeta(
            sessionID: fixture.sessionID,
            workingDir: fixture.workingDir,
            projectsDir: fixture.projectsDir
        )

        #expect(meta.isEmpty)
    }
}
