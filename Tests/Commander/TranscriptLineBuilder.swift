import Foundation

/**
 solid-name: TranscriptLineBuilder
 solid-category: test-fixture
 solid-description: Builds Claude JSONL transcript lines (assistant usage, tool results, agent calls) as JSON strings for parsing tests.
 */
struct TranscriptLineBuilder {
    func assistant(_ line: AssistantLine) -> String {
        let stamp = line.timestamp.isEmpty ? "" : #""timestamp":"\#(line.timestamp)","#
        return """
        {"type":"assistant",\(stamp)"message":{"id":"\(line.msgID)","model":"\(line.model)","usage":{"input_tokens":\(line.input),\
        "output_tokens":\(line.output),"cache_creation_input_tokens":\(line.cacheWrite),\
        "cache_read_input_tokens":\(line.cacheRead)},"content":[\(line.content.joined(separator: ","))]}}
        """
    }

    func toolUse(id: String, name: String) -> String {
        toolUse(id: id, name: name, input: "{}")
    }

    func toolUse(id: String, name: String, input: String) -> String {
        #"{"type":"tool_use","id":"\#(id)","name":"\#(name)","input":\#(input)}"#
    }

    func editInput(old: String, new: String) -> String {
        #"{"old_string":"\#(old)","new_string":"\#(new)"}"#
    }

    func writeInput(content: String) -> String {
        #"{"content":"\#(content)"}"#
    }

    func toolResult(toolUseID: String) -> String {
        userToolResult(toolUseID: toolUseID, stamp: "", patch: "")
    }

    func toolResult(toolUseID: String, timestamp: String) -> String {
        userToolResult(toolUseID: toolUseID, stamp: #""timestamp":"\#(timestamp)","#, patch: "")
    }

    func toolResult(toolUseID: String, patchLines: [String]) -> String {
        let quoted = patchLines.map { "\"\($0)\"" }.joined(separator: ",")
        let patch = #","toolUseResult":{"structuredPatch":[{"lines":[\#(quoted)]}]}"#
        return userToolResult(toolUseID: toolUseID, stamp: "", patch: patch)
    }

    func agentCall(toolID: String, description: String, subagentType: String) -> String {
        let input = #"{"description":"\#(description)","subagent_type":"\#(subagentType)"}"#
        return assistant(AssistantLine(
            msgID: "call-\(toolID)",
            output: 1,
            content: [toolUse(id: toolID, name: "Agent", input: input)]
        ))
    }

    func agentResultWithTextList(toolUseID: String, agentID: String) -> String {
        #"""
        {"type":"user","message":{"content":[{"type":"tool_result","tool_use_id":"\#(toolUseID)",\#
        "content":[{"type":"text","text":"done\nagentId: \#(agentID) (for resuming)"}]}]}}
        """#
    }

    func agentResultWithText(toolUseID: String, agentID: String) -> String {
        #"""
        {"type":"user","message":{"content":[{"type":"tool_result","tool_use_id":"\#(toolUseID)",\#
        "content":"agentId: \#(agentID) done"}]}}
        """#
    }

    func workingDirHeader(cwd: String) -> String {
        #"{"type":"user","cwd":"\#(cwd)","message":{"content":[]}}"#
    }

    func spawnedByUser(parentID: String) -> String {
        ##"""
        {"type":"user","entrypoint":"sdk-cli",\##
        "message":{"role":"user","content":"# spawned-by: \##(parentID)\n\nPrompt"}}
        """##
    }

    private func userToolResult(toolUseID: String, stamp: String, patch: String) -> String {
        """
        {"type":"user",\(stamp)"message":{"content":[{"type":"tool_result","tool_use_id":"\(toolUseID)",\
        "content":"ok"}]}\(patch)}
        """
    }
}
