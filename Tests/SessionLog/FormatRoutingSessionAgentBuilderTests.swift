@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Format Routing Session Agent Builder")
struct FormatRoutingSessionAgentBuilderTests {
    private let file = URL(fileURLWithPath: "/tmp/any.jsonl")
    private let agents = AgentInfoStub()

    private func makeRouter(format: StatsSessionFile.Format?) -> FormatRoutingSessionAgentBuilder {
        FormatRoutingSessionAgentBuilder(
            detector: SessionFormatDetectorStub(format: format),
            builders: [
                .claude: SessionAgentBuilderStub(agent: agents.makeAgent(pid: 1)),
                .codex: SessionAgentBuilderStub(agent: agents.makeAgent(pid: 2))
            ]
        )
    }

    @Test("Router delegates Claude files to the Claude builder")
    func delegatesClaude() {
        #expect(makeRouter(format: .claude).makeAgent(from: file)?.pid == 1)
    }

    @Test("Router delegates Codex files to the Codex builder")
    func delegatesCodex() {
        #expect(makeRouter(format: .codex).makeAgent(from: file)?.pid == 2)
    }

    @Test("Router returns nothing for an unknown format")
    func returnsNothingForUnknownFormat() {
        #expect(makeRouter(format: nil).makeAgent(from: file) == nil)
    }
}
