/**
 solid-name: ToolDataParsing
 solid-category: abstraction
 solid-description: Contract for parsing tool arguments into ToolData objects.
 */
protocol ToolDataParsing {
    func parseToolData(name: String, input: [String: Any]) -> ToolData
}

/**
 solid-name: ToolDataParser
 solid-category: service
 solid-description: Decodes tool and function-call argument dictionaries into structured ToolData objects through the decoder registered for
   the tool name, then the MCP decoder, then the fallback decoder.
 */
struct ToolDataParser: ToolDataParsing {
    private let decodersByName: [String: ToolDataDecoding]
    private let mcpDecoder: NamedToolDataDecoding
    private let fallbackDecoder: ToolDataDecoding

    init(
        decodersByName: [String: ToolDataDecoding],
        mcpDecoder: NamedToolDataDecoding,
        fallbackDecoder: ToolDataDecoding
    ) {
        self.decodersByName = decodersByName
        self.mcpDecoder = mcpDecoder
        self.fallbackDecoder = fallbackDecoder
    }

    func parseToolData(name: String, input: [String: Any]) -> ToolData {
        let toolInput = ToolInput(input)
        if let decoder = decodersByName[name] {
            return decoder.decode(toolInput)
        }
        return mcpDecoder.decode(name: name, input: toolInput) ?? fallbackDecoder.decode(toolInput)
    }
}
