import Foundation

/**
 solid-name: CodexSubagentDetailsLoader
 solid-category: utility
 solid-stack: [structured-concurrency]
 solid-description: Loads the Codex child sessions of an agent off the main actor and maps them to subagents.
 */
struct CodexSubagentDetailsLoader: SubagentDetailsLoading {
    private let threadID: String
    private let codexSessions: CodexSessionInspecting
    private let mapper: CodexSubagentMapping

    init(threadID: String, codexSessions: CodexSessionInspecting, mapper: CodexSubagentMapping) {
        self.threadID = threadID
        self.codexSessions = codexSessions
        self.mapper = mapper
    }

    func load(current _: SubagentDetailsSnapshot) async -> SubagentDetailsSnapshot {
        let sessions = codexSessions
        let parentThreadID = threadID
        // SQLite queries and JSONL file I/O must not run on the main actor.
        let childSessions = await Task.detached(priority: .utility) {
            sessions.childSessions(parentThreadID: parentThreadID, now: Date())
        }.value

        return SubagentDetailsSnapshot(
            subagents: childSessions.map(mapper.makeSubagent),
            parentTools: [:],
            codexSessions: Dictionary(uniqueKeysWithValues: childSessions.map { ($0.threadID, $0) })
        )
    }
}
