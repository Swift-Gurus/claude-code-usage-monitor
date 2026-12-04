@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: LogMessageParserStub
 solid-category: test-double
 solid-description: Returns canned log messages and counts how many times a log file was parsed.
 */
final class LogMessageParserStub: LogMessageParsing {
    private(set) var parseCount = 0
    private let messages: [LogMessage]

    init(messages: [LogMessage]) {
        self.messages = messages
    }

    func parseMessages(at _: URL) -> [LogMessage] {
        parseCount += 1
        return messages
    }
}
