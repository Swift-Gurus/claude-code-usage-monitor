@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: ClaudeLogParserFactoryTests
 solid-category: unit-test
 solid-description: Verifies the Claude log parser factory assembles a parser that turns transcript lines into display messages.
 */
@Suite("Claude Log Parser Factory")
struct ClaudeLogParserFactoryTests {
    private let factory = ClaudeLogParserFactory()
    private let fixtureProvider = TemporaryJSONLFixtureProvider()
    private let toolUseTranscript = """
    {"type":"assistant","message":{"id":"msg_1","model":"claude-opus-4-6","usage":{"input_tokens":10,"output_tokens":20},\
    "content":[{"type":"tool_use","id":"toolu_1","name":"mcp__ide__getDiagnostics","input":{}}]}}
    """
    private let hookTranscript = """
    {"type":"assistant","message":{"id":"msg_1","model":"claude-opus-4-6","usage":{"input_tokens":10,"output_tokens":20},\
    "content":[{"type":"tool_use","id":"toolu_1","name":"Bash","input":{"command":"ls"}}]}}
    {"type":"system","subtype":"stop_hook_summary","toolUseID":"toolu_1","uuid":"u1","hookInfos":[{"command":"check.sh","durationMs":5}],\
    "hookErrors":[]}
    """

    @Test("Parser parses assistant tool calls")
    func parsesAssistantToolCalls() throws {
        let messages = try parse(toolUseTranscript)

        guard case .mcp = messages.first?.toolCalls.first?.data else {
            Issue.record("Expected an MCP tool call")
            return
        }
    }

    @Test("Parser turns hook summaries into system messages")
    func turnsHookSummariesIntoSystemMessages() throws {
        let messages = try parse(hookTranscript)

        #expect(messages.last?.role == .system)
        #expect(messages.last?.toolCalls.count == 1)
    }

    private func parse(_ transcript: String) throws -> [LogMessage] {
        let parser = factory.makeParser()
        return try fixtureProvider.withFixture(content: transcript) { parser.parseMessages(at: $0) }
    }
}
