@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: AssistantMessageParsingTests
 solid-category: unit-test
 solid-description: Verifies how assistant transcript lines become messages with text, thinking, tool calls and token usage.
 */
@Suite("Assistant Message Parsing")
struct AssistantMessageParsingTests {
    private let sut = ClaudeLogParsingSUT()

    @Test("Text, thinking and usage are read from the content")
    func textThinkingAndUsageAreRead() throws {
        let content = #"[{"type":"thinking","thinking":"hmm"},{"type":"thinking","thinking":"more"},{"type":"text","text":"hi"},"#
            + #"{"type":"text","text":""}]"#
        let usage = #"{"input_tokens":1,"output_tokens":2,"cache_creation_input_tokens":3,"cache_read_input_tokens":4}"#

        let message = try #require(sut.parse([sut.lines.assistant(messageID: "m1", content: content, usage: usage)]).first)

        #expect(message.id == "m1")
        #expect(message.role == .assistant)
        #expect(message.model == "claude-opus-4-6")
        #expect(message.thinking == "hmm\n\nmore")
        #expect(message.textContent == ["hi"])
        #expect(message.usage?.inputTokens == 1)
        #expect(message.usage?.outputTokens == 2)
        #expect(message.usage?.cacheCreationTokens == 3)
        #expect(message.usage?.cacheReadTokens == 4)
    }

    @Test("Missing usage fields default to zero")
    func missingUsageFieldsDefaultToZero() throws {
        let line = sut.lines.assistant(messageID: "m1", content: #"[{"type":"text","text":"hi"}]"#, usage: "{}")

        let message = try #require(sut.parse([line]).first)

        #expect(message.usage?.inputTokens == 0)
        #expect(message.usage?.cacheReadTokens == 0)
    }

    @Test("Content without displayable items produces no message")
    func emptyContentProducesNoMessage() throws {
        let line = sut.lines.assistant(messageID: "m1", content: #"[{"type":"text","text":""},{"type":"other"}]"#)

        #expect(try sut.parse([line]).isEmpty)
    }

    @Test("Tool use without name or input is skipped")
    func toolUseWithoutNameOrInputIsSkipped() throws {
        let content = #"[{"type":"tool_use","id":"t1","input":{}},{"type":"tool_use","id":"t2","name":"Bash"}]"#

        #expect(try sut.parse([sut.lines.assistant(messageID: "m1", content: content)]).isEmpty)
    }

    @Test("Tool use keeps its id and parsed data")
    func toolUseKeepsIdAndData() throws {
        let line = sut.lines.assistantToolUse(messageID: "m1", toolID: "t1", name: "Grep", input: #"{"pattern":"x"}"#)

        let call = try #require(sut.parse([line]).first?.toolCalls.first)

        #expect(call.id == "t1")
        #expect(call.name == "Grep")
        #expect(call.data.summary == "x")
    }

    @Test("Streamed partials with one message id merge into one message")
    func streamedPartialsMerge() throws {
        let first = sut.lines.assistantToolUse(messageID: "m1", toolID: "t1", name: "Grep", input: #"{"pattern":"x"}"#)
        let second = sut.lines.assistantToolUse(messageID: "m1", toolID: "t2", name: "Glob", input: #"{"pattern":"y"}"#)

        let messages = try sut.parse([first, second])

        #expect(messages.count == 1)
        #expect(messages.first?.toolCalls.map(\.id) == ["t1", "t2"])
    }

    @Test("Hook progress attaches to a merged assistant message by tool id")
    func hookAttachesToAssistantByToolID() throws {
        let tool = sut.lines.assistantToolUse(messageID: "m1", toolID: "t1", name: "Grep", input: #"{"pattern":"x"}"#)

        let messages = try sut.parse([tool, sut.lines.hookProgress(toolUseID: "t1", uuid: "u1")])

        #expect(messages.first?.toolCalls.map(\.name) == ["Grep", "Hook"])
    }
}
