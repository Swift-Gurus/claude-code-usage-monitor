@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Session Format Detector")
struct SessionFormatDetectorTests {
    private let file = URL(fileURLWithPath: "/tmp/any.jsonl")

    private func detect(_ records: [[String: Any]]) -> StatsSessionFile.Format? {
        SessionFormatDetector(headerReader: JSONLHeaderReaderStub(records: records)).detectFormat(of: file)
    }

    @Test("Detector recognizes Codex by session_meta")
    func recognizesCodex() {
        #expect(detect([["type": "session_meta"]]) == .codex)
    }

    @Test("Detector recognizes Claude by other records")
    func recognizesClaude() {
        #expect(detect([["type": "mode"], ["type": "user"]]) == .claude)
    }

    @Test("Detector returns nothing without records")
    func returnsNothingWithoutRecords() {
        #expect(detect([]) == nil)
    }
}
