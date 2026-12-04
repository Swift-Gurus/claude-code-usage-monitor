@testable import ClaudeUsageBarLib
import Foundation
import Testing

@MainActor
@Suite("Agent idle state")
struct AgentIdleStateTests {
    private let staleSeconds: TimeInterval = 3_600

    @Test("Recently updated agent is active")
    func recentUpdateIsActive() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }

        let agent = try await reloadedAgent(sut, updatedAgo: 5)

        #expect(agent?.isIdle == false)
    }

    @Test("Stale agent without transcript activity is idle")
    func staleAgentIsIdle() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }

        let agent = try await reloadedAgent(sut, updatedAgo: staleSeconds)

        #expect(agent?.isIdle == true)
    }

    @Test("Stale agent with a freshly modified parent transcript is active")
    func freshParentTranscriptIsActive() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        try sut.fixture.writeParentTranscript(lines: [], modified: Date())

        let agent = try await reloadedAgent(sut, updatedAgo: staleSeconds)

        #expect(agent?.isIdle == false)
    }

    @Test("Stale agent with an old parent transcript is idle")
    func oldParentTranscriptIsIdle() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        try sut.fixture.writeParentTranscript(lines: [], modified: Date(timeIntervalSinceNow: -staleSeconds))

        let agent = try await reloadedAgent(sut, updatedAgo: staleSeconds)

        #expect(agent?.isIdle == true)
    }

    @Test("Stale agent with a freshly modified subagent transcript is active")
    func freshSubagentTranscriptIsActive() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        try sut.fixture.writeParentTranscript(lines: [], modified: Date(timeIntervalSinceNow: -staleSeconds))
        try sut.fixture.writeSubagentTranscript(named: "agent-1", lines: [], modified: Date())

        let agent = try await reloadedAgent(sut, updatedAgo: staleSeconds)

        #expect(agent?.isIdle == false)
    }

    @Test("Stale agent with only old subagent transcripts is idle")
    func oldSubagentTranscriptIsIdle() async throws {
        let sut = try AgentTrackerSUT()
        defer { sut.tearDown() }
        let old = Date(timeIntervalSinceNow: -staleSeconds)
        try sut.fixture.writeParentTranscript(lines: [], modified: old)
        try sut.fixture.writeSubagentTranscript(named: "agent-1", lines: [], modified: old)

        let agent = try await reloadedAgent(sut, updatedAgo: staleSeconds)

        #expect(agent?.isIdle == true)
    }

    private func reloadedAgent(_ sut: AgentTrackerSUT, updatedAgo seconds: TimeInterval) async throws -> AgentInfo? {
        let process = try sut.startProcess(named: "claude")
        let file = sut.fixture.agentFile(pid: process.pid, updatedAt: Date().timeIntervalSince1970 - seconds)
        try sut.fixture.writeAgentFile(file, source: .cli)
        return await sut.reload().first { $0.pid == process.pid }
    }
}
