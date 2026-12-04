@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: TranscriptActivityCheckerStub
 solid-category: test-double
 solid-description: Reports recent transcript activity for a fixed set of pids.
 */
struct TranscriptActivityCheckerStub: TranscriptActivityChecking {
    let activePIDs: Set<Int>

    func hasRecentActivity(for agent: AgentInfo, now _: Date) -> Bool {
        activePIDs.contains(agent.pid)
    }
}
