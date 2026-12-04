@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: DesktopSessionAgentMapperSUT
 solid-category: test-fixture
 solid-description: Prepares the desktop session agent mapper with stubbed usage and subagent stats, and builds desktop sessions and accounts.
 */
struct DesktopSessionAgentMapperSUT {
    let pid = 1_234_567
    let account = Account(name: "Work", claudeDir: "/accounts/work/.claude")

    func makeMapper(usage: SessionUsage?, subagentStats: [String: SourceModelStats]) -> DesktopSessionAgentMapper {
        DesktopSessionAgentMapper(
            usageReader: DesktopSessionUsageReader(
                usageParser: SessionUsageParserStub(usage: usage),
                subagentCosts: SubagentCostParserStub(stats: subagentStats),
                projects: ClaudeProjectLocator(
                    defaultProjectsDir: URL(fileURLWithPath: "/projects"),
                    pathEncoder: SessionPathEncoderAdapter()
                )
            ),
            models: ClaudeModelAdapter(),
            pidGenerator: SyntheticPIDGeneratorStub(pid: pid)
        )
    }

    func makeSession(id: String, model: String) -> DesktopSession {
        DesktopSession(
            cliSessionID: id,
            cwd: "/work/app",
            originCwd: "/work/app",
            model: model,
            title: "Fix bug",
            worktreeName: "calm-fox",
            branch: "claude/calm-fox",
            lastActivityAt: Date(timeIntervalSince1970: 5_000)
        )
    }

    func makeUsage() -> SessionUsage {
        SessionUsage(
            model: "claude-opus-4-6",
            displayModel: "Opus 4.6",
            costUSD: 4.5,
            contextPercent: 37,
            linesAdded: 10,
            linesRemoved: 3,
            sessionID: "cli-1",
            workingDir: "/work/app",
            agentName: "",
            startedAt: Date(timeIntervalSince1970: 1_000),
            lastUpdatedAt: Date(timeIntervalSince1970: 1_090)
        )
    }
}
