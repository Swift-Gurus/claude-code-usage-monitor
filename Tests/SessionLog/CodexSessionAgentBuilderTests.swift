@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Codex Session Agent Builder")
struct CodexSessionAgentBuilderTests {
    private let sut = CodexSessionAgentBuilderSUT()

    @Test("Builder produces a Codex agent rooted at the derived Codex home")
    func producesCodexAgent() throws {
        let agent = try #require(sut.makeBuilder().makeAgent(from: sut.rolloutFile))

        #expect(agent.source == .codex)
        #expect(agent.claudeDir == sut.codexHome)
        #expect(agent.sessionID == sut.threadID)
        #expect(agent.accountID == sut.identity.accountID)
        #expect(agent.accountName == "Codex")
    }

    @Test("Codex account identity matches the tracker identifier")
    func identityMatchesTracker() {
        #expect(sut.identity.accountID.uuidString == "5A4C2F3A-6F5E-4F53-9D6B-1A8D7A2F4E11")
    }

    @Test("Builder rejects a file without a sessions ancestor")
    func rejectsMissingSessionsAncestor() {
        let file = URL(fileURLWithPath: "/tmp/other/rollout.jsonl")

        #expect(sut.makeBuilder().makeAgent(from: file) == nil)
    }

    @Test("Builder rejects a file without session_meta")
    func rejectsMissingSessionMeta() {
        let builder = sut.makeBuilder(records: [["type": "event_msg"]])

        #expect(builder.makeAgent(from: sut.rolloutFile) == nil)
    }

    @Test("Builder rejects a thread the repository cannot find")
    func rejectsUnknownThread() {
        let builder = sut.makeBuilderWithoutSession()

        #expect(builder.makeAgent(from: sut.rolloutFile) == nil)
    }
}
