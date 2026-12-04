@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexPayloadLines
 solid-category: test-fixture
 solid-description: Builds Codex rollout lines for messages, reasoning, command results and MCP completions with optional payload fields.
 */
struct CodexPayloadLines {
    private let stamp = "2026-08-05T19:52:55.000Z"

    func message(content: String?) -> String {
        line(type: "response_item", payload: [#""type":"message""#, #""role":"assistant""#, field("content", content)])
    }

    func reasoning(summary: String?) -> String {
        line(type: "response_item", payload: [#""type":"reasoning""#, field("summary", summary)])
    }

    func toolCall(callID: String) -> String {
        line(
            type: "response_item",
            payload: [#""type":"custom_tool_call""#, #""name":"exec""#, #""input":"run""#, #""call_id":"\#(callID)""#]
        )
    }

    func commandEnd(callID: String, output: String, success: String?) -> String {
        line(
            type: "event_msg",
            payload: [
                #""type":"exec_command_end""#,
                #""call_id":"\#(callID)""#,
                #""aggregated_output":"\#(output)""#,
                field("success", success)
            ]
        )
    }

    func mcpEnd(callID: String, result: String) -> String {
        line(
            type: "event_msg",
            payload: [
                #""type":"mcp_tool_call_end""#,
                #""call_id":"\#(callID)""#,
                #""invocation":{"server":"srv","tool":"run","arguments":{}}"#,
                #""duration":{"secs":0,"nanos":1}"#,
                #""result":{"Ok":\#(result)}"#
            ]
        )
    }

    func joined(_ lines: [String]) -> String {
        lines.joined(separator: "\n")
    }

    func results(of messages: [LogMessage]) -> String {
        messages.flatMap(\.toolResultContents.values).joined(separator: "\n")
    }

    private func field(_ key: String, _ value: String?) -> String? {
        value.map { #""\#(key)":\#($0)"# }
    }

    private func line(type: String, payload: [String?]) -> String {
        #"{"timestamp":"\#(stamp)","type":"\#(type)","payload":{\#(payload.compactMap(\.self).joined(separator: ","))}}"#
    }
}
