/**
 solid-name: ToolDataParserFactory
 solid-category: factory
 solid-description: Creates the tool data parser by registering one decoder per known tool name beside the MCP and fallback decoders.
 */
struct ToolDataParserFactory {
    func makeParser() -> ToolDataParser {
        let commandDecoder = BashToolDecoder()
        return ToolDataParser(
            decodersByName: [
                "Edit": EditToolDecoder(),
                "Write": WriteToolDecoder(),
                "Read": ReadToolDecoder(),
                "Bash": commandDecoder,
                "exec_command": commandDecoder,
                "Grep": GrepToolDecoder(),
                "Glob": GlobToolDecoder(),
                "Agent": AgentToolDecoder(),
                "TaskCreate": TaskCreateToolDecoder(),
                "TaskUpdate": TaskUpdateToolDecoder(),
                "TodoWrite": TodoWriteToolDecoder(),
                "Skill": SkillToolDecoder(),
                "WebSearch": WebSearchToolDecoder(),
                "WebFetch": WebFetchToolDecoder(),
                "AskUserQuestion": AskUserQuestionToolDecoder(),
                "ExitPlanMode": ExitPlanModeToolDecoder()
            ],
            mcpDecoder: MCPToolDecoder(),
            fallbackDecoder: OtherToolDecoder()
        )
    }
}
