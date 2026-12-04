public enum LogTarget: Equatable {
    case codexSession(CodexSession)
    case parent
    case subagent(SubagentInfo)

    /// True for `.parent`, false otherwise. Centralizes the parent-check so callers
    /// don't need to pattern-match on the concrete case.
    public var isParent: Bool {
        if case .parent = self {
            return true
        }
        return false
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.parent, .parent):
            true

        case let (.subagent(a), .subagent(b)):
            a.agentID == b.agentID

        case let (.codexSession(a), .codexSession(b)):
            a.threadID == b.threadID

        default:
            false
        }
    }

    /// Display title for this target. `agentName` supplies the `.parent` case's title
    /// since a bare LogTarget has no agent context of its own.
    public func displayTitle(agentName: String) -> String {
        switch self {
        case .parent:
            agentName

        case let .subagent(sub):
            sub.model

        case let .codexSession(session):
            session.title.isEmpty ? session.model : session.title
        }
    }
}
