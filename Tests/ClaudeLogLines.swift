import Foundation

/**
 solid-name: ClaudeLogLines
 solid-category: test-fixture
 solid-description: Builds Claude transcript JSONL lines for assistant, user, hook and summary entries.
 */
struct ClaudeLogLines {
    private let standardUsage = #"{"input_tokens":10,"output_tokens":20}"#

    func assistantToolUse(messageID: String, toolID: String, name: String, input: String) -> String {
        assistant(
            messageID: messageID,
            content: #"[{"type":"tool_use","id":"\#(toolID)","name":"\#(name)","input":\#(input)}]"#
        )
    }

    func assistant(messageID: String, content: String) -> String {
        assistant(messageID: messageID, content: content, usage: standardUsage)
    }

    func assistant(messageID: String, content: String, usage: String) -> String {
        #"{"type":"assistant","message":{"id":"\#(messageID)","model":"claude-opus-4-6","usage":\#(usage),"content":\#(content)}}"#
    }

    func user(content: String) -> String {
        user(content: content, toolUseResult: nil)
    }

    func user(content: String, toolUseResult: String?) -> String {
        let extra = toolUseResult.map { #","toolUseResult":\#($0)"# } ?? ""
        return #"{"type":"user","message":{"role":"user","content":\#(content)}\#(extra)}"#
    }

    func toolResult(toolID: String, content: String) -> String {
        toolResult(toolID: toolID, content: content, isError: false)
    }

    func toolResult(toolID: String, content: String, isError: Bool) -> String {
        #"[{"type":"tool_result","tool_use_id":"\#(toolID)","is_error":\#(isError),"content":\#(content)}]"#
    }

    func hookProgress(toolUseID: String, uuid: String) -> String {
        #"{"type":"progress","uuid":"\#(uuid)","toolUseID":"\#(toolUseID)","data":{"type":"hook_progress","hookEvent":"PreToolUse","#
            + #""hookName":"PreToolUse:Bash","command":"check.sh"}}"#
    }

    func attachment(_ body: String, uuid: String) -> String {
        #"{"type":"attachment","uuid":"\#(uuid)","attachment":{\#(body)}}"#
    }

    func stopHookSummary(toolUseID: String, uuid: String, infos: String, errors: String) -> String {
        #"{"type":"system","subtype":"stop_hook_summary","toolUseID":"\#(toolUseID)","uuid":"\#(uuid)","#
            + #""hookInfos":\#(infos),"hookErrors":\#(errors)}"#
    }
}
