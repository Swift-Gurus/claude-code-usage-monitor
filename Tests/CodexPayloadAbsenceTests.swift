@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: CodexPayloadAbsenceTests
 solid-category: unit-test
 solid-description: Verifies Codex payload content, summary, success and MCP result fields behave the same when absent, null, empty or set.
 */
@Suite("Codex payload absent fields")
struct CodexPayloadAbsenceTests {
    private let runner: CodexMessagesScenarioRunning = CodexScenarioRunnerFactory().makeMessagesRunner()
    private let lines = CodexPayloadLines()

    @Test("Message content text becomes a message")
    func messageWithContent() throws {
        let messages = try runner.messages(lines.message(content: #"[{"type":"output_text","text":"hello"}]"#))

        #expect(messages.flatMap(\.textContent) == ["hello"])
    }

    @Test("Message without content key, with null or with empty content adds no message")
    func messageWithoutContent() throws {
        for content in [nil, "null", "[]"] {
            let messages = try runner.messages(lines.message(content: content))

            #expect(messages.isEmpty)
        }
    }

    @Test("Reasoning summary text becomes thinking")
    func reasoningWithSummary() throws {
        let messages = try runner.messages(lines.reasoning(summary: #"[{"type":"summary_text","text":"think"}]"#))

        #expect(messages.compactMap(\.thinking) == ["think"])
    }

    @Test("Reasoning without summary key, with null or with empty summary adds no thinking")
    func reasoningWithoutSummary() throws {
        for summary in [nil, "null", "[]"] {
            let messages = try runner.messages(lines.reasoning(summary: summary))

            #expect(messages.compactMap(\.thinking).isEmpty)
        }
    }

    @Test("Command result reports completed, failed or no status from its success flag")
    func commandStatus() throws {
        let expectations: [(success: String?, text: String)] = [
            ("true", "out\n\nstatus: completed"),
            ("false", "out\n\nstatus: failed"),
            ("null", "out"),
            (nil, "out")
        ]
        for expectation in expectations {
            let messages = try runner.messages(lines.joined([
                lines.toolCall(callID: "c1"),
                lines.commandEnd(callID: "c1", output: "out", success: expectation.success)
            ]))

            #expect(lines.results(of: messages) == expectation.text)
        }
    }

    @Test("MCP result reports its error flag and content text")
    func mcpResultStatus() throws {
        let results = [
            #"{"content":[{"type":"text","text":"body"}],"isError":false}"#: ["body", "status: completed"],
            #"{"content":[{"type":"text","text":"body"}],"isError":true}"#: ["body", "status: failed"],
            #"{"content":[{"type":"text","text":"body"}]}"#: ["body"],
            #"{"content":[{"type":"text","text":"body"}],"isError":null}"#: ["body"],
            #"{"isError":false}"#: ["status: completed"],
            #"{"content":[],"isError":true}"#: ["status: failed"],
            #"{"content":null}"#: [],
            "{}": []
        ]
        for (result, expected) in results {
            let messages = try runner.messages(lines.mcpEnd(callID: "m1", result: result))
            let text = lines.results(of: messages)

            for part in expected {
                #expect(text.contains(part), "\(result) lacks \(part)")
            }
            #expect(text.contains("status: failed") == expected.contains("status: failed"), "\(result)")
            #expect(text.contains("status: completed") == expected.contains("status: completed"), "\(result)")
            #expect(text.contains("body") == expected.contains("body"), "\(result)")
        }
    }
}
