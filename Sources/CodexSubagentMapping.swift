/**
 solid-name: CodexSubagentMapping
 solid-category: abstraction
 solid-description: Contract for converting a Codex child session into subagent info.
 */
protocol CodexSubagentMapping {
    func makeSubagent(from session: CodexSession) -> SubagentInfo
}
