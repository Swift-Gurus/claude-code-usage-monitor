public enum ToolData {
    case agent(AgentToolData)
    case askUserQuestion(AskUserQuestionToolData)
    case bash(BashToolData)
    case edit(EditToolData)
    case exitPlanMode(ExitPlanModeToolData)
    case glob(GlobToolData)
    case grep(GrepToolData)
    case hook(HookToolData)
    case mcp(MCPToolData)
    case other(raw: [String: String])
    case read(ReadToolData)
    case skill(SkillToolData)
    case taskCreate(TaskCreateToolData)
    case taskUpdate(TaskUpdateToolData)
    case todoWrite(TodoWriteToolData)
    case webFetch(WebFetchToolData)
    case webSearch(WebSearchToolData)
    case write(WriteToolData)

    /// The hook payload for `.hook` cases, nil otherwise. Lets callers avoid pattern
    /// matching on the concrete case when they only care about hook data.
    public var hookData: HookToolData? {
        if case let .hook(d) = self {
            return d
        }
        return nil
    }

    /// Whether this tool has expandable detail content.
    public var hasDetail: Bool {
        switch self {
        case .taskUpdate:
            false

        default:
            true
        }
    }

    /// Whether this tool needs an interactive prompt (permission or question).
    public var needsPrompt: Bool {
        switch self {
        case .bash, .edit, .write, .askUserQuestion, .exitPlanMode:
            true

        default:
            false
        }
    }
}
