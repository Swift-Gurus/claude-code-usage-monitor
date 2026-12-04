@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("JSONL Header Reader")
struct JSONLHeaderReaderTests {
    private let directories = IsolatedTemporaryDirectoryProvider()

    @Test("Reader skips malformed and partial lines")
    func skipsMalformedAndPartialLines() throws {
        try directories.withDirectory { root in
            let file = try SessionLogFixtureDirectory(root: root).writeFile(
                named: "a.jsonl",
                lines: [#"{"type":"mode"}"#, "not json", #"{"type":"user"}"#, #"{"type":"par"#]
            )

            let records = JSONLHeaderReader(lineLimit: 10).readHeaderRecords(at: file)

            #expect(records.compactMap { $0["type"] as? String } == ["mode", "user"])
        }
    }

    @Test("Reader respects the line limit")
    func respectsLineLimit() throws {
        try directories.withDirectory { root in
            let lines = (0 ..< 5).map { #"{"n":\#($0)}"# }
            let file = try SessionLogFixtureDirectory(root: root).writeFile(named: "a.jsonl", lines: lines)

            let records = JSONLHeaderReader(lineLimit: 2).readHeaderRecords(at: file)

            #expect(records.count == 2)
        }
    }

    @Test("Reader returns nothing for a missing file")
    func returnsNothingForMissingFile() {
        let missing = URL(fileURLWithPath: "/nonexistent/\(UUID().uuidString).jsonl")

        #expect(JSONLHeaderReader(lineLimit: 5).readHeaderRecords(at: missing).isEmpty)
    }
}
