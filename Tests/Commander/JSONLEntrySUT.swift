@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: JSONLEntrySUT
 solid-category: test-fixture
 solid-description: Decodes transcript line fragments into entries and reads back the tool calls, tool result ID and diff line counts they carry.
 */
struct JSONLEntrySUT {
    func entry(message: String) throws -> JSONLEntry {
        try decode([#""message":\#(message)"#])
    }

    func entry(toolUseResult: String) throws -> JSONLEntry {
        try decode([#""toolUseResult":\#(toolUseResult)"#])
    }

    func entryWithoutFields() throws -> JSONLEntry {
        try decode([])
    }

    func hasMessage(_ entry: JSONLEntry) -> Bool {
        entry.message != nil
    }

    func toolNames(of entry: JSONLEntry) -> [String] {
        entry.message?.toolCalls.map(\.name) ?? []
    }

    func toolResultID(of entry: JSONLEntry) -> String? {
        entry.message?.toolResultID
    }

    func diffCounts(of entry: JSONLEntry) -> [Int] {
        entry.toolUseResult.map { [$0.addedRemoved.added, $0.addedRemoved.removed] } ?? []
    }

    private func decode(_ fields: [String]) throws -> JSONLEntry {
        let json = "{" + ([#""type":"user""#] + fields).joined(separator: ",") + "}"
        return try JSONDecoder().decode(JSONLEntry.self, from: Data(json.utf8))
    }
}
