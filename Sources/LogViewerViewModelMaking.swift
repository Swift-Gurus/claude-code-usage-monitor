/**
 solid-name: LogViewerViewModelMaking
 solid-category: abstraction
 solid-description: Contract for creating the log viewer view model for an agent and log target.
 */
protocol LogViewerViewModelMaking {
    func makeViewModel(agent: AgentInfo, target: LogTarget) -> LogViewerViewModel
}
