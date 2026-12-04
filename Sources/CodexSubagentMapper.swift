/**
 solid-name: CodexSubagentMapper
 solid-category: utility
 solid-description: Converts a Codex child session into subagent info with its model, context window and location label.
 */
struct CodexSubagentMapper: CodexSubagentMapping {
    func makeSubagent(from session: CodexSession) -> SubagentInfo {
        let locationLabel = session.cwd.split(separator: "/").last.map(String.init) ?? ""
        return SubagentInfo(
            agentID: session.threadID,
            model: session.model.isEmpty ? "Codex" : session.model,
            cost: 0,
            lastInputTokens: session.currentContextTokens,
            linesAdded: 0,
            linesRemoved: 0,
            toolCounts: [:],
            description: session.title,
            subagentType: locationLabel,
            contextWindow: session.contextWindow,
            lastModified: session.updatedAt.timeIntervalSince1970,
            worktreeName: "",
            sourceLabel: "Codex Task"
        )
    }
}
