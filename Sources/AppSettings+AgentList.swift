public extension AppSettings {
    var agentSortOrder: AgentSortOrder {
        get { agentList.agentSortOrder }
        set { agentList.agentSortOrder = newValue }
    }

    var subagentSortOrder: SubagentSortOrder {
        get { agentList.subagentSortOrder }
        set { agentList.subagentSortOrder = newValue }
    }

    var subagentContextBudget: SubagentContextBudget {
        get { agentList.subagentContextBudget }
        set { agentList.subagentContextBudget = newValue }
    }

    var maxVisibleAgents: Int {
        get { agentList.maxVisibleAgents }
        set { agentList.maxVisibleAgents = newValue }
    }

    var maxVisibleSubagents: Int {
        get { agentList.maxVisibleSubagents }
        set { agentList.maxVisibleSubagents = newValue }
    }

    var maxVisibleLogMessages: Int {
        get { agentList.maxVisibleLogMessages }
        set { agentList.maxVisibleLogMessages = newValue }
    }
}
