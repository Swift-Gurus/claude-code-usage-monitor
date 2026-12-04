@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: AgentTrackerFixture
 solid-category: test-fixture
 solid-description: Lays out a temporary Claude account directory with agent files, parent transcripts and subagent transcripts for agent
   tracking tests.
 */
struct AgentTrackerFixture {
    let root: URL
    let workingDir = "/work/app"
    let sessionID = "session-1"
    private let files: SessionLogFixtureDirectory
    private let day = DayFormatter().dayString(from: Date())

    var account: Account {
        Account(name: "Test", claudeDir: root.path)
    }

    var parentTranscript: URL {
        root.appendingPathComponent("projects/-work-app/\(sessionID).jsonl")
    }

    init() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("AgentTracker-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        files = SessionLogFixtureDirectory(root: root)
    }

    func dayDirectory(for source: AgentSource) -> URL {
        let usage = root.appendingPathComponent("usage")
        let base = source == .commander ? usage.appendingPathComponent("commander") : usage
        return base.appendingPathComponent(day)
    }

    func usageFile(named name: String, source: AgentSource) -> URL {
        dayDirectory(for: source).appendingPathComponent(name)
    }

    func agentFile(pid: Int, updatedAt: TimeInterval) -> AgentFileData {
        agentFile(pid: pid, workingDir: workingDir, sessionID: sessionID, updatedAt: updatedAt)
    }

    func agentFile(pid: Int, workingDir: String, sessionID: String, updatedAt: TimeInterval) -> AgentFileData {
        AgentFileData(
            pid: pid,
            model: "Opus 4.6",
            agentName: "builder",
            contextPercent: 42,
            contextWindow: 200_000,
            cost: 1.5,
            linesAdded: 10,
            linesRemoved: 4,
            workingDir: workingDir,
            sessionID: sessionID,
            durationMs: 5_000,
            apiDurationMs: 2_000,
            updatedAt: updatedAt
        )
    }

    func writeAgentFile(_ data: AgentFileData, source: AgentSource) throws {
        let directory = dayDirectory(for: source)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder().encode(data).write(to: directory.appendingPathComponent("\(data.pid).agent.json"))
    }

    func writeParentTranscript(lines: [String], modified: Date) throws {
        try files.writeFile(named: "projects/-work-app/\(sessionID).jsonl", lines: lines, modified: modified)
    }

    func writeSubagentTranscript(named name: String, lines: [String], modified: Date) throws {
        try files.writeFile(
            named: "projects/-work-app/\(sessionID)/subagents/\(name).jsonl",
            lines: lines,
            modified: modified
        )
    }

    func remove() {
        try? FileManager.default.removeItem(at: root)
    }
}
