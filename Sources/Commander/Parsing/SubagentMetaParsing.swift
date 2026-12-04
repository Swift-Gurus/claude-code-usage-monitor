import Foundation

/**
 solid-name: SubagentMetaParsing
 solid-category: abstraction
 solid-description: Contract for mapping subagent IDs to the description and type their parent session gave them.
 */
protocol SubagentMetaParsing {
    func parseSubagentMeta(sessionID: String, workingDir: String, projectsDir: URL?) -> [String: SubagentMeta]
}

/**
 solid-name: SubagentMetaParser
 solid-category: service
 solid-description: Builds a map of agent ID to SubagentMeta from the parent JSONL by linking Agent tool_use calls to the tool_result that
   reports the agent ID.
 */
struct SubagentMetaParser: SubagentMetaParsing {
    private let projects: ClaudeProjectLocating
    private let lineReader: JSONLRawLineReading
    private let callIndexer: AgentCallIndexing
    private let agentIDs: AgentIDExtracting

    init(
        projects: ClaudeProjectLocating,
        lineReader: JSONLRawLineReading,
        callIndexer: AgentCallIndexing,
        agentIDs: AgentIDExtracting
    ) {
        self.projects = projects
        self.lineReader = lineReader
        self.callIndexer = callIndexer
        self.agentIDs = agentIDs
    }

    func parseSubagentMeta(sessionID: String, workingDir: String, projectsDir: URL?) -> [String: SubagentMeta] {
        let url = projects.transcriptURL(sessionID: sessionID, workingDir: workingDir, projectsDir: projectsDir)
        let records = lineReader.readLines(at: url)
        let calls = callIndexer.index(records)

        // Find tool_results that match and extract agentId
        var result: [String: SubagentMeta] = [:]
        for item in toolResultItems(in: records) {
            guard let toolUseID = item["tool_use_id"] as? String, let call = calls[toolUseID] else { continue }

            for text in texts(of: item) {
                if let agentID = agentIDs.agentID(in: text) {
                    result["agent-\(agentID)"] = SubagentMeta(description: call.description, subagentType: call.subagentType)
                }
            }
        }
        return result
    }

    private func toolResultItems(in records: [[String: Any]]) -> [[String: Any]] {
        records.filter { $0["type"] as? String == "user" }
            .compactMap { ($0["message"] as? [String: Any])?["content"] as? [[String: Any]] }
            .flatMap(\.self)
            .filter { $0["type"] as? String == "tool_result" }
    }

    /// The tool_result content is either a list of text blocks or a plain string.
    private func texts(of item: [String: Any]) -> [String] {
        if let blocks = item["content"] as? [[String: Any]] {
            return blocks.compactMap { $0["text"] as? String }
        }
        return (item["content"] as? String).map { [$0] } ?? []
    }
}
