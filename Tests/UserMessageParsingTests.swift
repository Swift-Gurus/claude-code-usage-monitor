@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: UserMessageParsingTests
 solid-category: unit-test
 solid-description: Verifies how user transcript lines become log messages with text, tool results and prompt responses.
 */
@Suite("User Message Parsing")
struct UserMessageParsingTests {
    private let sut = ClaudeLogParsingSUT()

    @Test("Text items become user text content")
    func textItemsBecomeUserText() throws {
        let messages = try sut.parse([sut.lines.user(content: #"[{"type":"text","text":"hello"},{"type":"text","text":""}]"#)])

        #expect(messages.count == 1)
        #expect(messages.first?.id == "user-0")
        #expect(messages.first?.role == .user)
        #expect(messages.first?.textContent == ["hello"])
    }

    @Test("Plain string content becomes one user text")
    func plainStringContentBecomesUserText() throws {
        let messages = try sut.parse([sut.lines.user(content: #""just text""#)])

        #expect(messages.first?.id == "user-0")
        #expect(messages.first?.textContent == ["just text"])
    }

    @Test("Empty plain string content is dropped")
    func emptyPlainStringContentIsDropped() throws {
        let messages = try sut.parse([sut.lines.user(content: #""""#)])

        #expect(messages.isEmpty)
    }

    @Test("Items without text or tool results produce no message")
    func itemsWithoutDisplayableContentProduceNoMessage() throws {
        let messages = try sut.parse([sut.lines.user(content: #"[{"type":"image"}]"#)])

        #expect(messages.isEmpty)
    }

    @Test("String tool result is captured and registered")
    func stringToolResultIsCaptured() throws {
        let content = sut.lines.toolResult(toolID: "t1", content: #""done""#)

        let message = try #require(sut.parse([sut.lines.user(content: content)]).first)

        #expect(message.toolResultIDs == ["t1"])
        #expect(message.toolResultContents["t1"] == "done")
        #expect(message.textContent.isEmpty)
    }

    @Test("Nested tool result texts are joined with new lines")
    func nestedToolResultTextsAreJoined() throws {
        let nested = #"[{"type":"text","text":"a"},{"type":"text","text":"b"}]"#
        let content = sut.lines.toolResult(toolID: "t1", content: nested)

        let message = try #require(sut.parse([sut.lines.user(content: content)]).first)

        #expect(message.toolResultContents["t1"] == "a\nb")
    }

    @Test("Empty tool result content is not recorded")
    func emptyToolResultContentIsNotRecorded() throws {
        let content = sut.lines.toolResult(toolID: "t1", content: #""""#)

        let message = try #require(sut.parse([sut.lines.user(content: content)]).first)

        #expect(message.toolResultIDs == ["t1"])
        #expect(message.toolResultContents.isEmpty)
    }

    @Test("Rejected tool result keeps the user feedback")
    func rejectedToolResultKeepsFeedback() throws {
        let content = sut.lines.toolResult(toolID: "t1", content: #""no""#, isError: true)
        let result = #""rejected. the user said:\n  use another way \n""#

        let message = try #require(sut.parse([sut.lines.user(content: content, toolUseResult: result)]).first)

        guard case let .rejected(feedback)? = message.toolResponses["t1"] else {
            Issue.record("Expected a rejected response")
            return
        }
        #expect(feedback == "use another way")
        #expect(message.textContent == ["use another way"])
    }

    @Test("Rejected tool result without feedback marker has empty feedback")
    func rejectedToolResultWithoutMarkerHasEmptyFeedback() throws {
        let content = sut.lines.toolResult(toolID: "t1", content: #""no""#, isError: true)

        let message = try #require(sut.parse([sut.lines.user(content: content, toolUseResult: #""plain""#)]).first)

        guard case let .rejected(feedback)? = message.toolResponses["t1"] else {
            Issue.record("Expected a rejected response")
            return
        }
        #expect(feedback.isEmpty)
        #expect(message.textContent.isEmpty)
    }

    @Test("Question answers become an answered response and text")
    func questionAnswersBecomeAnsweredResponse() throws {
        let content = sut.lines.toolResult(toolID: "t1", content: #""ok""#)

        let message = try #require(sut.parse([sut.lines.user(content: content, toolUseResult: #"{"answers":{"Q":"Yes"}}"#)]).first)

        guard case let .answered(answers)? = message.toolResponses["t1"] else {
            Issue.record("Expected an answered response")
            return
        }
        #expect(answers == ["Q": "Yes"])
        #expect(message.textContent == ["Yes"])
    }

    @Test("Plan results become an approved response")
    func planResultsBecomeApprovedResponse() throws {
        let content = sut.lines.toolResult(toolID: "t1", content: #""ok""#)

        let message = try #require(sut.parse([sut.lines.user(content: content, toolUseResult: #"{"plan":"p"}"#)]).first)

        guard case .approved? = message.toolResponses["t1"] else {
            Issue.record("Expected an approved response")
            return
        }
        #expect(message.textContent == ["Plan approved"])
    }

    @Test("Prompt tool results become an allowed response")
    func promptToolResultsBecomeAllowedResponse() throws {
        let assistant = sut.lines.assistantToolUse(messageID: "m1", toolID: "t1", name: "Bash", input: #"{"command":"ls"}"#)
        let content = sut.lines.toolResult(toolID: "t1", content: #""ok""#)

        let messages = try sut.parse([assistant, sut.lines.user(content: content)])

        guard case .approved? = messages.last?.toolResponses["t1"] else {
            Issue.record("Expected an approved response")
            return
        }
        #expect(messages.last?.textContent == ["Allowed"])
        #expect(messages.last?.id == "user-1")
    }

    @Test("Tool results of non prompt tools have no response")
    func nonPromptToolResultsHaveNoResponse() throws {
        let assistant = sut.lines.assistantToolUse(messageID: "m1", toolID: "t1", name: "Grep", input: #"{"pattern":"x"}"#)
        let content = sut.lines.toolResult(toolID: "t1", content: #""ok""#)

        let messages = try sut.parse([assistant, sut.lines.user(content: content)])

        #expect(messages.last?.toolResponses.isEmpty == true)
        #expect(messages.last?.textContent.isEmpty == true)
    }
}
