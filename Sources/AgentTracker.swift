import Foundation

@Observable
public final class AgentTracker {
    public var activeAgents: [AgentInfo] = []
    /// Subagent details keyed by PID — updated every reload cycle, drives reactive UI
    public var subagentDetails: [Int: [SubagentInfo]] = [:]
    /// Parent session tool counts keyed by PID — populated lazily when detail view opens
    public var parentToolCounts: [Int: [String: Int]] = [:]

    public var accounts: [Account]
    let codexSessions: CodexSessionInspecting
    private let runner: AgentReloadRunning

    init(accounts: [Account], codexSessions: CodexSessionInspecting, runner: AgentReloadRunning) {
        self.accounts = accounts
        self.codexSessions = codexSessions
        self.runner = runner
    }

    /// Reload agent list in the background. `completion` is called on the main thread
    /// after `activeAgents` has been updated — use it to clear loading indicators.
    public func reload(completion: (() -> Void)? = nil) {
        runner.reload(
            accounts: accounts,
            completion: completion,
            onAgents: { [weak self] agents in self?.activeAgents = agents },
            onStats: { [weak self] snapshot in self?.publish(snapshot) }
        )
    }

    private func publish(_ snapshot: AgentStatsSnapshot) {
        subagentDetails.merge(snapshot.subagentDetails) { _, new in new }
        parentToolCounts.merge(snapshot.parentToolCounts) { _, new in new }
    }
}
