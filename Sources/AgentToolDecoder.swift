/**
 solid-name: AgentToolDecoder
 solid-category: service
 solid-description: Decodes the input of the Agent tool into agent tool data.
 */
struct AgentToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .agent(AgentToolData(
            description: input.string("description"),
            prompt: input.string("prompt"),
            subagentType: input.string("subagent_type")
        ))
    }
}
