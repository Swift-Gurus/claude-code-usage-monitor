@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: JSONLEntryAbsenceTests
 solid-category: unit-test
 solid-description: Verifies transcript entries decode with absent, null and empty collections the same way as with filled ones.
 */
@Suite("JSONL entry absent collections")
struct JSONLEntryAbsenceTests {
    private let sut = JSONLEntrySUT()
    private let toolItems = #"[{"type":"tool_use","id":"t1","name":"Edit","input":{}},{"type":"tool_result","tool_use_id":"r1"}]"#

    @Test("Message content with items exposes its tool calls and result ID")
    func contentWithItems() throws {
        let entry = try sut.entry(message: #"{"content":\#(toolItems)}"#)

        #expect(sut.toolNames(of: entry) == ["Edit"])
        #expect(sut.toolResultID(of: entry) == "r1")
    }

    @Test("Message without content key has no tool calls or result ID")
    func contentKeyAbsent() throws {
        let entry = try sut.entry(message: #"{"id":"m1"}"#)

        #expect(sut.toolNames(of: entry).isEmpty)
        #expect(sut.toolResultID(of: entry) == nil)
    }

    @Test("Message with null content has no tool calls or result ID")
    func contentNull() throws {
        let entry = try sut.entry(message: #"{"content":null}"#)

        #expect(sut.toolNames(of: entry).isEmpty)
        #expect(sut.toolResultID(of: entry) == nil)
    }

    @Test("Message with empty content has no tool calls or result ID")
    func contentEmpty() throws {
        let entry = try sut.entry(message: #"{"content":[]}"#)

        #expect(sut.toolNames(of: entry).isEmpty)
        #expect(sut.toolResultID(of: entry) == nil)
    }

    @Test("Message with string content fails to decode")
    func contentString() {
        #expect(throws: DecodingError.self) {
            try sut.entry(message: #"{"content":"plain text"}"#)
        }
    }

    @Test("Entry without a message exposes no message")
    func messageAbsent() throws {
        let entry = try sut.entryWithoutFields()

        #expect(!sut.hasMessage(entry))
    }

    @Test("Patch hunks count their added and removed lines")
    func patchWithLines() throws {
        let patch = #"{"structuredPatch":[{"lines":["+a","-b","-c"," keep"]},{"lines":["+d"]}]}"#

        let entry = try sut.entry(toolUseResult: patch)

        #expect(sut.diffCounts(of: entry) == [2, 2])
    }

    @Test("Tool result without a patch counts nothing")
    func patchKeyAbsent() throws {
        let entry = try sut.entry(toolUseResult: #"{"other":1}"#)

        #expect(sut.diffCounts(of: entry) == [0, 0])
    }

    @Test("Tool result with a null patch counts nothing")
    func patchNull() throws {
        let entry = try sut.entry(toolUseResult: #"{"structuredPatch":null}"#)

        #expect(sut.diffCounts(of: entry) == [0, 0])
    }

    @Test("Tool result with an empty patch counts nothing")
    func patchEmpty() throws {
        let entry = try sut.entry(toolUseResult: #"{"structuredPatch":[]}"#)

        #expect(sut.diffCounts(of: entry) == [0, 0])
    }

    @Test("Hunks without lines count nothing and do not hide other hunks")
    func hunkLinesAbsent() throws {
        let patch = #"{"structuredPatch":[{},{"lines":null},{"lines":["+a"]}]}"#

        let entry = try sut.entry(toolUseResult: patch)

        #expect(sut.diffCounts(of: entry) == [1, 0])
    }

    @Test("A patch of the wrong type counts nothing and keeps the entry")
    func patchWrongType() throws {
        let entry = try sut.entry(toolUseResult: #"{"structuredPatch":"oops"}"#)

        #expect(sut.diffCounts(of: entry) == [0, 0])
    }

    @Test("A hunk whose lines have the wrong type discards the whole patch")
    func hunkLinesWrongType() throws {
        let patch = #"{"structuredPatch":[{"lines":["+a"]},{"lines":"oops"}]}"#

        let entry = try sut.entry(toolUseResult: patch)

        #expect(sut.diffCounts(of: entry) == [0, 0])
    }

    @Test("A tool result that is not an object counts nothing")
    func toolResultNotObject() throws {
        let entry = try sut.entry(toolUseResult: #""plain""#)

        #expect(sut.diffCounts(of: entry) == [0, 0])
    }
}
