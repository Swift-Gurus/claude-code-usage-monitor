@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Agent idle evaluation")
struct AgentIdleEvaluatorTests {
    private let now = Date(timeIntervalSince1970: 10_000)
    private let agents = AgentInfoStub()

    private func makeSUT(activePIDs: Set<Int>) -> AgentIdleEvaluator {
        AgentIdleEvaluator(
            activity: TranscriptActivityCheckerStub(activePIDs: activePIDs),
            clock: CurrentDateProviderStub(date: now),
            window: 60
        )
    }

    @Test("An agent updated within the window is active")
    func recentlyUpdated() {
        let agent = agents.makeAgent(pid: 1, sessionID: "s", updatedAt: now.timeIntervalSince1970 - 30)

        #expect(makeSUT(activePIDs: []).reevaluate([agent]).map(\.isIdle) == [false])
    }

    @Test("A stale agent without transcript activity is idle")
    func stale() {
        let agent = agents.makeAgent(pid: 1, sessionID: "s", updatedAt: now.timeIntervalSince1970 - 600)

        #expect(makeSUT(activePIDs: []).reevaluate([agent]).map(\.isIdle) == [true])
    }

    @Test("A stale agent with recent transcript activity is active")
    func staleWithTranscriptActivity() {
        let agent = agents.makeAgent(pid: 1, sessionID: "s", updatedAt: now.timeIntervalSince1970 - 600)

        #expect(makeSUT(activePIDs: [1]).reevaluate([agent]).map(\.isIdle) == [false])
    }

    @Test("Transcript activity is ignored for agents without a session")
    func withoutSession() {
        let agent = agents.makeAgent(pid: 1, sessionID: "", updatedAt: now.timeIntervalSince1970 - 600)

        #expect(makeSUT(activePIDs: [1]).reevaluate([agent]).map(\.isIdle) == [true])
    }
}
