/**
 solid-name: SubagentDetailViewModelMaking
 solid-category: abstraction
 solid-description: Contract for creating the subagent detail view model for an agent.
 */
protocol SubagentDetailViewModelMaking {
    func makeViewModel(agent: AgentInfo, settings: AppSettings, codexSessions: CodexSessionInspecting) -> SubagentDetailViewModel
}
