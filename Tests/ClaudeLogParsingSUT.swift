@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: ClaudeLogParsingSUT
 solid-category: test-fixture
 solid-description: Parses transcript lines through the production Claude log parser using a temporary JSONL file.
 */
struct ClaudeLogParsingSUT {
    let lines = ClaudeLogLines()
    private let fixtureProvider = TemporaryJSONLFixtureProvider()

    func parse(_ transcript: [String]) throws -> [LogMessage] {
        let parser = ClaudeLogParserFactory().makeParser()
        return try fixtureProvider.withFixture(content: transcript.joined(separator: "\n")) { parser.parseMessages(at: $0) }
    }

    func hooks(in message: LogMessage) -> [HookToolData] {
        message.toolCalls.compactMap(\.data.hookData)
    }
}
