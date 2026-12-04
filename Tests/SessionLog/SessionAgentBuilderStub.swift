@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: SessionAgentBuilderStub
 solid-category: test-double
 solid-description: Builds a fixed agent for any file.
 */
struct SessionAgentBuilderStub: SessionAgentBuilding {
    let agent: AgentInfo?

    func makeAgent(from _: URL) -> AgentInfo? {
        agent
    }
}
