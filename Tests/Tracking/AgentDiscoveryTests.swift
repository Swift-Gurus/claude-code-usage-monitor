@testable import ClaudeUsageBarLib
import Foundation
import Testing

@MainActor
@Suite("Agent discovery")
struct AgentDiscoveryTests {
    @Test("Live claude process with a CLI agent file becomes a CLI agent")
    func discoversCLIAgent() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try sut.startProcess(named: "claude")
        try sut.fixture.writeAgentFile(sut.fixture.agentFile(pid: process.pid, updatedAt: Date().timeIntervalSince1970), source: .cli)

        let agents = await sut.reload().filter { $0.pid == process.pid }

        #expect(agents.count == 1)
        #expect(agents.first?.source == .cli)
        #expect(agents.first?.model == "Opus 4.6")
        #expect(agents.first?.agentName == "builder")
        #expect(agents.first?.cost == 1.5)
        #expect(agents.first?.accountName == "Test")
        #expect(agents.first?.claudeDir == sut.fixture.root.path)
    }

    @Test("Commander agent files become commander agents")
    func discoversCommanderAgent() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try sut.startProcess(named: "claude")
        let file = sut.fixture.agentFile(pid: process.pid, updatedAt: Date().timeIntervalSince1970)
        try sut.fixture.writeAgentFile(file, source: .commander)

        let agents = await sut.reload().filter { $0.pid == process.pid }

        #expect(agents.map(\.source) == [.commander])
    }

    @Test("Agent files of dead processes are skipped")
    func skipsDeadProcess() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try sut.startProcess(named: "claude")
        process.terminate()
        try sut.fixture.writeAgentFile(sut.fixture.agentFile(pid: process.pid, updatedAt: Date().timeIntervalSince1970), source: .cli)

        let agents = await sut.reload().filter { $0.pid == process.pid }

        #expect(agents.isEmpty)
    }

    @Test("Live processes that are not claude are skipped")
    func skipsNonClaudeProcess() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try sut.startProcess(named: "other-tool")
        try sut.fixture.writeAgentFile(sut.fixture.agentFile(pid: process.pid, updatedAt: Date().timeIntervalSince1970), source: .cli)

        let agents = await sut.reload().filter { $0.pid == process.pid }

        #expect(agents.isEmpty)
    }

    @Test("Worktree name is read from the original working directory")
    func extractsWorktreeNames() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let cli = try sut.startProcess(named: "claude")
        let desktop = try sut.startProcess(named: "claude")
        let plain = try sut.startProcess(named: "claude")
        let now = Date().timeIntervalSince1970
        for (process, dir) in [(cli, "/repo/.claude/worktrees/calm-fox/src"), (desktop, "/repo/.claude-worktrees/bold-owl"), (plain, "/repo")] {
            let file = sut.fixture.agentFile(pid: process.pid, workingDir: dir, sessionID: "", updatedAt: now)
            try sut.fixture.writeAgentFile(file, source: .cli)
        }

        let agents = await sut.reload()

        #expect(agents.first { $0.pid == cli.pid }?.worktreeName == "calm-fox")
        #expect(agents.first { $0.pid == desktop.pid }?.worktreeName == "bold-owl")
        #expect(agents.first { $0.pid == plain.pid }?.worktreeName.isEmpty == true)
    }

    @Test("Working directory is resolved to the project root that owns the transcript")
    func resolvesProjectRoot() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try sut.startProcess(named: "claude")
        let file = sut.fixture.agentFile(
            pid: process.pid,
            workingDir: "\(sut.fixture.workingDir)/Sources",
            sessionID: sut.fixture.sessionID,
            updatedAt: Date().timeIntervalSince1970
        )
        try sut.fixture.writeAgentFile(file, source: .cli)
        try sut.fixture.writeParentTranscript(lines: [], modified: Date())

        let agents = await sut.reload().filter { $0.pid == process.pid }

        #expect(agents.first?.workingDir == sut.fixture.workingDir)
    }

    @Test("Resolved project directory is persisted next to the agent file")
    func writesProjectAssociation() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let process = try sut.startProcess(named: "claude")
        try sut.fixture.writeAgentFile(sut.fixture.agentFile(pid: process.pid, updatedAt: Date().timeIntervalSince1970), source: .cli)

        _ = await sut.reload()

        let written = try String(contentsOf: sut.fixture.usageFile(named: "\(process.pid).project", source: .cli), encoding: .utf8)
        #expect(written == sut.fixture.workingDir)
    }

    @Test("Agents are sorted by pid")
    func sortsByPID() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let processes = try [sut.startProcess(named: "claude"), sut.startProcess(named: "claude"), sut.startProcess(named: "claude")]
        for process in processes.reversed() {
            let file = sut.fixture.agentFile(pid: process.pid, updatedAt: Date().timeIntervalSince1970)
            try sut.fixture.writeAgentFile(file, source: .cli)
        }

        let pids = await sut.reload().map(\.pid).filter { pid in processes.contains { $0.pid == pid } }

        #expect(pids == processes.map(\.pid).sorted())
    }
}
