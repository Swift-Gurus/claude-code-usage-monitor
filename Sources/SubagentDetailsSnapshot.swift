/**
 solid-name: SubagentDetailsSnapshot
 solid-category: model
 solid-description: Holds the loaded subagents, the parent tool counts and the Codex child sessions of one agent.
 */
struct SubagentDetailsSnapshot {
    var subagents: [SubagentInfo] = []
    var parentTools: [String: Int] = [:]
    var codexSessions: [String: CodexSession] = [:]
}
