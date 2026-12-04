@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Session subagent cost")
struct SessionSubagentCostTests {
    private let sut = ClaudeTranscriptSUT()
    private let lines = TranscriptLineBuilder()

    @Test("Costs of main, worktree and bare child sessions are merged per model")
    func mergesAllSources() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeSubagent(named: "agent-main", lines: [
            lines.assistant(AssistantLine(msgID: "a", input: 1_000_000, output: 1_000_000))
        ])
        try fixture.writeWorktreeSubagent(worktree: "wt", named: "agent-wt", lines: [
            lines.assistant(AssistantLine(msgID: "b", input: 1_000_000, output: 1_000_000))
        ])
        try fixture.writeProjectFile(named: "bare-1", lines: [
            lines.spawnedByUser(parentID: fixture.sessionID),
            lines.assistant(AssistantLine(msgID: "c", model: "claude-sonnet-4-6", input: 1_000_000, output: 1_000_000))
        ])

        let merged = sut.parseSubagents(
            sessionID: fixture.sessionID,
            workingDir: fixture.workingDir,
            projectsDir: fixture.projectsDir
        )

        #expect(abs((merged["Opus 4.6"]?.cost ?? 0) - 60.0) < 0.0001)
        #expect(abs((merged["Sonnet 4.6"]?.cost ?? 0) - 18.0) < 0.0001)
    }

    @Test("Lines are attributed to the first model of each subagent file")
    func attributesLinesToFirstModel() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let write = lines.toolUse(id: "w1", name: "Write", input: lines.writeInput(content: "1\\n2\\n3"))
        try fixture.writeSubagent(named: "agent-lines", lines: [
            lines.assistant(AssistantLine(msgID: "a", model: "claude-sonnet-4-6", input: 10, output: 10, content: [write])),
            lines.assistant(AssistantLine(msgID: "b", input: 10, output: 10)),
            lines.toolResult(toolUseID: "w1", patchLines: ["+1", "+2", "+3", "-0"])
        ])

        let merged = sut.parseSubagents(in: fixture.subagentsDir)

        #expect(merged["Sonnet 4.6"]?.linesAdded == 3)
        #expect(merged["Sonnet 4.6"]?.linesRemoved == 1)
        #expect(merged["Opus 4.6"]?.linesAdded == 0)
    }

    @Test("Subagent details count tools and fall back to input lines")
    func detailsToolsAndLines() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let edit = lines.toolUse(id: "e1", name: "Edit", input: lines.editInput(old: "a", new: "b\\nc"))
        let read = lines.toolUse(id: "r1", name: "Read")
        try fixture.writeSubagent(named: "agent-abc", lines: [
            lines.assistant(AssistantLine(
                msgID: "a",
                model: "claude-sonnet-4-6",
                input: 10,
                output: 10,
                content: [edit, read, read]
            ))
        ])
        let meta = ["agent-abc": sut.makeMeta(description: "Explore", subagentType: "Explore")]

        let details = sut.parseSubagentDetails(in: fixture.subagentsDir, meta: meta, worktreeName: "wt")

        #expect(details.count == 1)
        #expect(details[0].toolCounts == ["Edit": 1, "Read": 2])
        #expect(details[0].linesAdded == 2)
        #expect(details[0].linesRemoved == 1)
        #expect(details[0].description == "Explore")
        #expect(details[0].subagentType == "Explore")
        #expect(details[0].worktreeName == "wt")
    }

    @Test("Bare children carry tools, lines and title")
    func bareChildDetails() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let write = lines.toolUse(id: "w1", name: "Write", input: lines.writeInput(content: "1\\n2"))
        try fixture.writeProjectFile(named: "bare-2", lines: [
            lines.spawnedByUser(parentID: fixture.sessionID),
            #"{"type":"ai-title","aiTitle":"Titled"}"#,
            lines.assistant(AssistantLine(msgID: "a", model: "claude-sonnet-4-6", input: 10, output: 10, content: [write]))
        ])

        let children = sut.parseBareChildren(parentSessionID: fixture.sessionID, in: fixture.projectDir)

        #expect(children.count == 1)
        #expect(children[0].toolCounts == ["Write": 1])
        #expect(children[0].linesAdded == 2)
        #expect(children[0].description == "Titled")
        #expect(children[0].worktreeName.isEmpty)
    }
}
