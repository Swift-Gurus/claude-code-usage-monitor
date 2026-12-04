import Foundation

/**
 solid-name: AgentCallIndexing
 solid-category: abstraction
 solid-description: Contract for indexing the Agent tool calls found in raw transcript records by their tool_use ID.
 */
protocol AgentCallIndexing {
    func index(_ records: [[String: Any]]) -> [String: AgentToolCall]
}

/**
 solid-name: AgentCallIndexer
 solid-category: service
 solid-description: Collects Agent tool_use blocks of assistant records from raw JSON, because the typed entries do not keep the input
   fields needed here.
 */
struct AgentCallIndexer: AgentCallIndexing {
    func index(_ records: [[String: Any]]) -> [String: AgentToolCall] {
        var calls: [String: AgentToolCall] = [:]
        for record in records where record["type"] as? String == "assistant" {
            guard let message = record["message"] as? [String: Any],
                  let items = message["content"] as? [[String: Any]]
            else { continue }

            for item in items {
                guard item["type"] as? String == "tool_use",
                      item["name"] as? String == "Agent",
                      let toolID = item["id"] as? String,
                      let input = item["input"] as? [String: Any]
                else { continue }

                calls[toolID] = AgentToolCall(
                    description: input["description"] as? String ?? "",
                    subagentType: input["subagent_type"] as? String ?? ""
                )
            }
        }
        return calls
    }
}
