import Foundation

/**
 solid-name: SessionMessageStatsRecorder
 solid-category: service
 solid-description: Records one log message into session stats. Counts built-in tool calls by name, splits MCP calls by server and tool with their
   result payload size, skips hook-synthesized chips and adds the message's token usage.
 */
struct SessionMessageStatsRecorder {
    func record(_ message: LogMessage, resultContentByToolUseID: [String: String], into stats: inout SessionStats) {
        for toolCall in message.toolCalls {
            switch toolCall.data {
            case .hook:
                continue

            case let .mcp(data):
                recordMCPCall(data, toolUseID: toolCall.id, resultContentByToolUseID: resultContentByToolUseID, into: &stats.mcp)

            default:
                stats.tools.countsByName[toolCall.name, default: 0] += 1
            }
        }
        if let usage = message.usage {
            stats.tokens.add(usage)
        }
    }

    private func recordMCPCall(_ data: MCPToolData, toolUseID: String, resultContentByToolUseID: [String: String], into mcp: inout MCPCallStats) {
        mcp.byServer[data.serverName, default: MCPCallStats.ServerStats()].countsByTool[data.toolName, default: 0] += 1
        if let content = resultContentByToolUseID[toolUseID] {
            mcp.byServer[data.serverName, default: MCPCallStats.ServerStats()].payloadBytesByTool[data.toolName, default: 0] += content.utf8.count
        }
    }
}
