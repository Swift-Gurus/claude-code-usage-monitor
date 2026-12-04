/**
 solid-name: SubagentDetailActions
 solid-category: abstraction
 solid-description: Contract for triggering subagent data refresh and observation cycles.
 */
protocol SubagentDetailActions {
    func load() async
    func startPolling() async
}
