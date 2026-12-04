/**
 solid-name: NamedToolDataDecoding
 solid-category: abstraction
 solid-description: Contract for decoding tool input when the tool name itself carries the information, returning nil for names it does not own.
 */
protocol NamedToolDataDecoding {
    func decode(name: String, input: ToolInput) -> ToolData?
}

/**
 solid-name: MCPToolDecoder
 solid-category: service
 solid-description: Splits an mcp prefixed tool name into server and tool and decodes the input into MCP tool data.
 */
struct MCPToolDecoder: NamedToolDataDecoding {
    private let prefix = "mcp__"
    private let separator = "__"

    func decode(name: String, input: ToolInput) -> ToolData? {
        guard name.hasPrefix(prefix) else {
            return nil
        }
        let body = String(name.dropFirst(prefix.count))
        guard let sep = body.range(of: separator) else {
            return nil
        }
        let serverName = String(body[body.startIndex ..< sep.lowerBound])
        let toolName = String(body[sep.upperBound...])
        guard !serverName.isEmpty, !toolName.isEmpty else {
            return nil
        }
        return .mcp(MCPToolData(serverName: serverName, toolName: toolName, input: input.stringValues))
    }
}
