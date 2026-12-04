@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Claude Session Agent Builder Rejections")
struct ClaudeSessionAgentBuilderRejectionTests {
    private let sut = ClaudeSessionAgentBuilderSUT()

    @Test("Builder rejects a file outside a projects folder")
    func rejectsWrongLayout() {
        let file = URL(fileURLWithPath: "/tmp/elsewhere/folder/\(sut.sessionID).jsonl")

        #expect(sut.makeBuilder().makeAgent(from: file) == nil)
    }

    @Test("Builder rejects a cwd that does not encode to the folder name")
    func rejectsEncodingMismatch() {
        let records: [[String: Any]] = [["type": "user", "cwd": "/some/other/dir"]]

        #expect(sut.makeBuilder(records: records).makeAgent(from: sut.sessionFile) == nil)
    }

    @Test("Builder rejects a file without any cwd")
    func rejectsMissingCwd() {
        #expect(sut.makeBuilder(records: [["type": "mode"]]).makeAgent(from: sut.sessionFile) == nil)
    }
}
