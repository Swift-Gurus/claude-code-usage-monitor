@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Desktop session agent mapping")
struct DesktopSessionAgentMapperTests {
    private let sut = DesktopSessionAgentMapperSUT()

    @Test("Builds a desktop agent from the session and its transcript usage")
    func mapsSessionAndUsage() {
        let session = sut.makeSession(id: "cli-1", model: "claude-opus-4-6")
        let mapper = sut.makeMapper(usage: sut.makeUsage(), subagentStats: [:])

        let agent = mapper.makeAgents(from: [session], excluding: [], account: sut.account).first

        #expect(agent?.pid == sut.pid)
        #expect(agent?.source == .desktop)
        #expect(agent?.model == "Opus 4.6")
        #expect(agent?.agentName == "Fix bug")
        #expect(agent?.cost == 4.5)
        #expect(agent?.contextPercent == 37)
        #expect(agent?.durationMs == 90_000)
        #expect(agent?.updatedAt == 5_000)
        #expect(agent?.isIdle == false)
        #expect(agent?.sessionID == "cli-1")
        #expect(agent?.branch == "claude/calm-fox")
        #expect(agent?.worktreeName == "calm-fox")
    }

    @Test("Adds the lines changed by subagents")
    func sumsSubagentLines() {
        let stats = ["Opus 4.6": SourceModelStats(cost: 1, linesAdded: 5, linesRemoved: 2)]
        let mapper = sut.makeMapper(usage: sut.makeUsage(), subagentStats: stats)

        let agent = mapper.makeAgents(from: [sut.makeSession(id: "cli-1", model: "claude-opus-4-6")], excluding: [], account: nil).first

        #expect(agent?.linesAdded == 15)
        #expect(agent?.linesRemoved == 5)
    }

    @Test("Uses the account the agents are tracked under")
    func usesAccount() {
        let mapper = sut.makeMapper(usage: nil, subagentStats: [:])

        let agent = mapper.makeAgents(from: [sut.makeSession(id: "cli-1", model: "")], excluding: [], account: sut.account).first

        #expect(agent?.accountID == sut.account.id)
        #expect(agent?.accountName == "Work")
        #expect(agent?.claudeDir == "/accounts/work/.claude")
    }

    @Test("A session without a model is shown as Claude with no usage")
    func withoutModelOrUsage() {
        let mapper = sut.makeMapper(usage: nil, subagentStats: [:])

        let agent = mapper.makeAgents(from: [sut.makeSession(id: "cli-1", model: "")], excluding: [], account: nil).first

        #expect(agent?.model == "Claude")
        #expect(agent?.cost == 0)
        #expect(agent?.durationMs == 0)
        #expect(agent?.accountName == "Default")
    }

    @Test("Sessions that are already tracked are left out")
    func excludesTrackedSessions() {
        let mapper = sut.makeMapper(usage: nil, subagentStats: [:])
        let sessions = [sut.makeSession(id: "cli-1", model: ""), sut.makeSession(id: "cli-2", model: "")]

        let agents = mapper.makeAgents(from: sessions, excluding: ["cli-1"], account: nil)

        #expect(agents.map(\.sessionID) == ["cli-2"])
    }
}
