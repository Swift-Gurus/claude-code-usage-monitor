@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: LogURLResolverTests
 solid-category: unit-test
 solid-description: Verifies how agents and log targets resolve to transcript or rollout file locations.
 */
@Suite("Log URL Resolver")
struct LogURLResolverTests {
    private let directories = IsolatedTemporaryDirectoryProvider()
    private let resolver = LogURLResolverFactory().makeResolver()

    @Test("Parent target resolves to the session transcript")
    func parentResolvesToSessionTranscript() throws {
        try directories.withDirectory { root in
            let sut = LogURLResolverSUT(root: root)
            let agent = sut.makeAgent(source: .cli, homeDirectory: sut.claudeDir)

            let url = resolver.resolveURL(agent: agent, target: .parent)

            #expect(url.path == sut.projectDir.appendingPathComponent("sess-1.jsonl").path)
        }
    }

    @Test("Subagent resolves to the main subagents folder when the file exists")
    func subagentResolvesToMainFolder() throws {
        try directories.withDirectory { root in
            let sut = LogURLResolverSUT(root: root)
            let file = sut.subagentFile(in: sut.projectDir, id: "agent-1")
            try sut.touch(file)

            let url = resolver.resolveURL(agent: sut.makeAgent(source: .cli, homeDirectory: sut.claudeDir), target: sut.makeSubagent(id: "agent-1"))

            #expect(url.path == file.path)
        }
    }

    @Test("Subagent resolves to a worktree folder when the main one lacks the file")
    func subagentResolvesToWorktreeFolder() throws {
        try directories.withDirectory { root in
            let sut = LogURLResolverSUT(root: root)
            let file = sut.subagentFile(in: sut.worktreeProjectDir, id: "agent-1")
            try sut.touch(file)

            let url = resolver.resolveURL(agent: sut.makeAgent(source: .cli, homeDirectory: sut.claudeDir), target: sut.makeSubagent(id: "agent-1"))

            #expect(url.canonicalPath == file.canonicalPath)
        }
    }

    @Test("Subagent resolves to a bare transcript in the project root")
    func subagentResolvesToBareTranscript() throws {
        try directories.withDirectory { root in
            let sut = LogURLResolverSUT(root: root)
            let bare = sut.projectDir.appendingPathComponent("agent-1.jsonl")
            try sut.touch(bare)

            let url = resolver.resolveURL(agent: sut.makeAgent(source: .cli, homeDirectory: sut.claudeDir), target: sut.makeSubagent(id: "agent-1"))

            #expect(url.path == bare.path)
        }
    }

    @Test("Missing subagent falls back to the main folder path")
    func missingSubagentFallsBackToMainFolderPath() throws {
        try directories.withDirectory { root in
            let sut = LogURLResolverSUT(root: root)

            let url = resolver.resolveURL(agent: sut.makeAgent(source: .cli, homeDirectory: sut.claudeDir), target: sut.makeSubagent(id: "agent-1"))

            #expect(url.path == sut.subagentFile(in: sut.projectDir, id: "agent-1").path)
        }
    }

    @Test("Codex agents without a rollout resolve to the sessions directory")
    func codexAgentsWithoutRolloutResolveToSessionsDirectory() throws {
        try directories.withDirectory { root in
            let sut = LogURLResolverSUT(root: root)
            let agent = sut.makeAgent(source: .codex, homeDirectory: sut.codexHome.root)

            let url = resolver.resolveURL(agent: agent, target: .parent)

            #expect(url.path == sut.codexHome.paths.sessionsDirectory.path)
        }
    }

    @Test("Codex agents resolve the rollout of the targeted session or subagent thread")
    func codexAgentsResolveTargetedThread() throws {
        try directories.withDirectory { root in
            let sut = LogURLResolverSUT(root: root)
            let rollout = try sut.codexHome.writeRollout(threadID: "11111111-1111-1111-1111-111111111111", lines: ["{}"])
            let agent = sut.makeAgent(source: .codex, homeDirectory: sut.codexHome.root, sessionID: "11111111-1111-1111-1111-111111111111")

            #expect(resolver.resolveURL(agent: agent, target: .parent).canonicalPath == rollout.canonicalPath)
            #expect(resolver.resolveURL(agent: agent, target: sut.makeSubagent(id: "x")).canonicalPath == rollout.canonicalPath)
        }
    }

    @Test("Codex session targets resolve by their own thread id")
    func codexSessionTargetsResolveByThreadID() throws {
        try directories.withDirectory { root in
            let sut = LogURLResolverSUT(root: root)
            let threadID = "22222222-2222-2222-2222-222222222222"
            let rollout = try sut.codexHome.writeRollout(threadID: threadID, lines: ["{}"])
            let agent = sut.makeAgent(source: .codex, homeDirectory: sut.codexHome.root)

            let url = resolver.resolveURL(agent: agent, target: .codexSession(sut.makeCodexSession(threadID: threadID)))

            #expect(url.canonicalPath == rollout.canonicalPath)
        }
    }

    @Test("Claude agents resolve a Codex session target to the session transcript")
    func claudeAgentsResolveCodexTargetToTranscript() throws {
        try directories.withDirectory { root in
            let sut = LogURLResolverSUT(root: root)
            let agent = sut.makeAgent(source: .cli, homeDirectory: sut.claudeDir)

            let url = resolver.resolveURL(agent: agent, target: .codexSession(sut.makeCodexSession(threadID: "x")))

            #expect(url.path == sut.projectDir.appendingPathComponent("sess-1.jsonl").path)
        }
    }
}
