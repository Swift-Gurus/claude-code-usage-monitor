@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Claude Session Agent Builder")
struct ClaudeSessionAgentBuilderTests {
    private let sut = ClaudeSessionAgentBuilderSUT()

    @Test("Builder fills agent fields from a valid layout")
    func fillsAgentFromValidLayout() throws {
        let agent = try #require(sut.makeBuilder().makeAgent(from: sut.sessionFile))

        #expect(agent.sessionID == sut.sessionID)
        #expect(agent.workingDir == sut.cwd)
        #expect(agent.claudeDir == sut.claudeDir)
        #expect(agent.projectsDir.path == sut.claudeDir + "/projects")
        #expect(agent.model == "claude-opus-4")
        #expect(agent.source == .cli)
        #expect(agent.isIdle)
        #expect(agent.pid == sut.pid)
        #expect(agent.updatedAt == sut.modified.timeIntervalSince1970)
    }

    @Test("Resolved log URL equals the picked file")
    func resolvedURLEqualsPickedFile() throws {
        let agent = try #require(sut.makeBuilder().makeAgent(from: sut.sessionFile))

        let resolved = LogURLResolverFactory().makeResolver().resolveURL(agent: agent, target: .parent)

        #expect(resolved.path == sut.sessionFile.path)
    }

    @Test("Builder falls back to a generic model name")
    func fallsBackToGenericModel() throws {
        let records: [[String: Any]] = [["type": "user", "cwd": sut.cwd]]

        let agent = try #require(sut.makeBuilder(records: records).makeAgent(from: sut.sessionFile))

        #expect(agent.model == "Claude")
    }

    @Test("Builder adopts the matching account")
    func adoptsMatchingAccount() throws {
        let account = Account(name: "Work", claudeDir: sut.claudeDir + "/", alias: "Work Alias")
        let other = Account(name: "Other", claudeDir: "/tmp/another/.claude")

        let agent = try #require(sut.makeBuilder(accounts: [other, account]).makeAgent(from: sut.sessionFile))

        #expect(agent.accountID == account.id)
        #expect(agent.accountName == "Work Alias")
    }

    @Test("Builder keeps default account naming without a match")
    func keepsDefaultAccountWithoutMatch() throws {
        let other = Account(name: "Other", claudeDir: "/tmp/another/.claude")

        let agent = try #require(sut.makeBuilder(accounts: [other]).makeAgent(from: sut.sessionFile))

        #expect(agent.accountName == "Default")
    }
}
