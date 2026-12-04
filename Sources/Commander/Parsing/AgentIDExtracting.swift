import Foundation

/**
 solid-name: AgentIDExtracting
 solid-category: abstraction
 solid-description: Contract for extracting the agent ID that a tool result text reports.
 */
protocol AgentIDExtracting {
    func agentID(in text: String) -> String?
}

/**
 solid-name: AgentIDExtractor
 solid-category: utility
 solid-description: Extracts the hexadecimal ID following the agentId marker of a tool result text.
 */
struct AgentIDExtractor: AgentIDExtracting {
    /// Format: "agentId: abc123def456 (for resuming..."
    func agentID(in text: String) -> String? {
        guard let range = text.range(of: "agentId: ") else {
            return nil
        }
        let id = String(text[range.upperBound...].prefix(while: \.isHexDigit))
        return id.isEmpty ? nil : id
    }
}
