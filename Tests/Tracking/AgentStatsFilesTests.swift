@testable import ClaudeUsageBarLib
import Foundation
import Testing

@MainActor
@Suite("Agent stats files")
struct AgentStatsFilesTests {
    private let lines = TranscriptLineBuilder()

    private var parentLines: [String] {
        let tools = [
            lines.toolUse(id: "t1", name: "Read"),
            lines.toolUse(id: "t2", name: "Read"),
            lines.toolUse(id: "t3", name: "Bash")
        ]
        return [lines.assistant(AssistantLine(msgID: "p1", output: 1, content: tools))]
    }

    private var subagentLines: [String] {
        [lines.assistant(AssistantLine(msgID: "s1", model: "claude-opus-4-6", input: 1_000_000, output: 1_000_000))]
    }

    @Test("Subagent costs are merged per model into the pid subagents file")
    func writesSubagentStats() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try await trackedProcess(sut)

        let data = await sut.waitForFile(at: sut.fixture.usageFile(named: "\(process.pid).subagents.json", source: .cli))
        let stats = try data.map { try JSONDecoder().decode([String: SourceModelStats].self, from: $0) }

        #expect(stats?.keys.sorted() == ["Opus 4.6"])
        #expect(abs((stats?["Opus 4.6"]?.cost ?? 0) - 30) < 0.01)
    }

    @Test("Subagent details are written to file and published")
    func writesSubagentDetails() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try await trackedProcess(sut)

        let data = await sut.waitForFile(at: sut.fixture.usageFile(named: "\(process.pid).subagent-details.json", source: .cli))
        let written = try data.map { try JSONDecoder().decode([SubagentInfo].self, from: $0) }
        let published = await sut.waitForSubagentDetails(pid: process.pid)

        #expect(written?.map(\.agentID) == ["agent-abc"])
        #expect(published.map(\.agentID) == ["agent-abc"])
    }

    @Test("Parent tool counts are written to file and published")
    func writesParentToolCounts() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try await trackedProcess(sut)

        let data = await sut.waitForFile(at: sut.fixture.usageFile(named: "\(process.pid).parent-tools.json", source: .cli))
        let written = try data.map { try JSONDecoder().decode([String: Int].self, from: $0) }
        let published = await sut.waitForParentToolCounts(pid: process.pid)

        #expect(written == ["Read": 2, "Bash": 1])
        #expect(published == ["Read": 2, "Bash": 1])
    }

    @Test("Commander agents write their stats under the commander folder")
    func writesCommanderStats() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try await trackedProcess(sut, source: .commander)

        let data = await sut.waitForFile(at: sut.fixture.usageFile(named: "\(process.pid).subagents.json", source: .commander))

        #expect(data != nil)
    }

    @Test("Parent sessions without tool calls publish no counts and write no file")
    func skipsParentToolCountsWithoutTools() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let toollessParent = [lines.assistant(AssistantLine(msgID: "p1", output: 1))]
        let process = try await trackedProcess(sut, parent: toollessParent)

        let details = await sut.waitForSubagentDetails(pid: process.pid)
        let file = sut.fixture.usageFile(named: "\(process.pid).parent-tools.json", source: .cli)

        #expect(details.map(\.agentID) == ["agent-abc"])
        #expect(sut.parentToolCounts[process.pid] == nil)
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }

    private func trackedProcess(_ sut: AgentTrackerSUT, source: AgentSource = .cli) async throws -> FakeProcess {
        try await trackedProcess(sut, parent: parentLines, source: source)
    }

    private func trackedProcess(_ sut: AgentTrackerSUT, parent: [String], source: AgentSource = .cli) async throws -> FakeProcess {
        let process = try sut.startProcess(named: "claude")
        try sut.fixture.writeAgentFile(sut.fixture.agentFile(pid: process.pid, updatedAt: Date().timeIntervalSince1970), source: source)
        try sut.fixture.writeParentTranscript(lines: parent, modified: Date())
        try sut.fixture.writeSubagentTranscript(named: "agent-abc", lines: subagentLines, modified: Date())
        _ = await sut.reload()
        return process
    }
}
