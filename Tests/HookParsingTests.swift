@testable import ClaudeUsageBarLib
import XCTest

final class HookParsingTests: XCTestCase {
    func testInspectorWriteHasBlockingHookAttached() throws {
        let path = "/Users/crowea/.claude/projects/-Users-crowea-Developer-Swift-Gurus-claude-code-inspector/"
            + "54c6d4b8-029c-4627-9443-48fa83e567cb.jsonl"
        guard FileManager.default.fileExists(atPath: path) else {
            throw XCTSkip("inspector session not present")
        }
        let msgs = ClaudeLogParserFactory().makeParser().parseMessages(at: URL(fileURLWithPath: path))
        let writesWithHook = msgs.filter { message in
            message.toolCalls.contains { $0.name == "Write" } && message.toolCalls.contains { $0.data.hookData != nil }
        }
        XCTAssertFalse(writesWithHook.isEmpty, "expected at least one Write message with a hook chip")
    }

    /// Old-format session: hook_progress + stop_hook_summary should produce TWO chips (start + complete).
    func testOldFormatHookHasStartAndCompleteChips() throws {
        let finder = PairedHookSessionFinder(projectsPath: "/Users/crowea/.claude/projects")
        guard finder.projectsExist else {
            throw XCTSkip("no projects")
        }
        guard let found = finder.find() else { throw XCTSkip("no paired start+complete hooks found") }
        XCTAssertGreaterThan(found.tally.starts, 0)
        XCTAssertGreaterThan(found.tally.completes, 0)
    }
}
