@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: LogURLResolverSUT
 solid-category: test-fixture
 solid-description: Prepares agents, subagents and transcript files for the production log URL resolver in a temporary home.
 */
struct LogURLResolverSUT {
    let root: URL
    let cwd = "/Users/me/proj"
    let sessionID = "sess-1"

    var claudeDir: URL {
        root.appendingPathComponent(".claude")
    }

    var projectDir: URL {
        claudeDir.appendingPathComponent("projects").appendingPathComponent(SessionPathEncoderAdapter().encodeProjectPath(cwd))
    }

    var worktreeProjectDir: URL {
        claudeDir.appendingPathComponent("projects")
            .appendingPathComponent(SessionPathEncoderAdapter().encodeProjectPath(cwd) + "--claude-worktrees-wt1")
    }

    var codexHome: CodexHomeFixture {
        CodexHomeFixture(root: root.appendingPathComponent(".codex"))
    }

    func makeAgent(source: AgentSource, homeDirectory: URL) -> AgentInfo {
        makeAgent(source: source, homeDirectory: homeDirectory, sessionID: sessionID)
    }

    func makeCodexSession(threadID: String) -> CodexSession {
        CodexSession(
            threadID: threadID,
            title: "",
            cwd: cwd,
            model: "m",
            updatedAt: .distantPast,
            startedAt: .distantPast,
            totalTokens: 0,
            currentContextTokens: 0,
            contextWindow: 0,
            rateLimits: nil
        )
    }

    func makeAgent(source: AgentSource, homeDirectory: URL, sessionID: String) -> AgentInfo {
        AgentInfo(
            pid: 1,
            model: "m",
            agentName: "",
            contextPercent: 0,
            contextWindow: 0,
            cost: 0,
            linesAdded: 0,
            linesRemoved: 0,
            workingDir: cwd,
            sessionID: sessionID,
            durationMs: 0,
            apiDurationMs: 0,
            updatedAt: 0,
            cpuUsage: 0,
            isIdle: true,
            source: source,
            claudeDir: homeDirectory.path
        )
    }

    func makeSubagent(id: String) -> LogTarget {
        .subagent(SubagentInfo(agentID: id, model: "m", cost: 0, lastInputTokens: 0))
    }

    func subagentFile(in projectDirectory: URL, id: String) -> URL {
        projectDirectory.appendingPathComponent(sessionID).appendingPathComponent("subagents").appendingPathComponent("\(id).jsonl")
    }

    func touch(_ url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("{}".utf8).write(to: url)
    }
}
