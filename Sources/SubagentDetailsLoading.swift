/**
 solid-name: SubagentDetailsLoading
 solid-category: abstraction
 solid-description: Contract for loading the latest subagent details of an agent on top of the current snapshot.
 */
protocol SubagentDetailsLoading {
    func load(current: SubagentDetailsSnapshot) async -> SubagentDetailsSnapshot
}
