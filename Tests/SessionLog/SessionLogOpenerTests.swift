@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Session Log Opener")
struct SessionLogOpenerTests {
    private let sut = SessionLogOpenerSUT()

    @Test("Opener returns the agent built from the located file")
    func returnsBuiltAgent() throws {
        let agent = try #require(sut.makeOpener().openSessionLog())

        #expect(agent.pid == sut.agent.pid)
    }

    @Test("Opener returns nil when nothing is picked")
    func returnsNilWithoutPick() {
        #expect(sut.makeOpenerWithoutPick().openSessionLog() == nil)
    }

    @Test("Opener returns nil when no session file is located")
    func returnsNilWithoutLocatedFile() {
        #expect(sut.makeOpenerWithoutLocatedFile().openSessionLog() == nil)
    }

    @Test("Opener returns nil when the agent cannot be built")
    func returnsNilWithoutAgent() {
        #expect(sut.makeOpenerWithoutAgent().openSessionLog() == nil)
    }
}
