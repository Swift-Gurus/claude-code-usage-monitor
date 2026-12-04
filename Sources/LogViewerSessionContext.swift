/**
 solid-name: LogViewerSessionContext
 solid-category: model
 solid-description: Describes the agent session behind the log viewer, exposing its terminal bridge, input ability, title and stop action.
 */
struct LogViewerSessionContext {
    let agent: AgentInfo
    let target: LogTarget
    let sessionManager: SessionManager?
    let onStop: (() -> Void)?

    var bridge: TTYBridge? {
        sessionManager?.bridge(for: agent.pid)
    }

    var canSendInput: Bool {
        target.isParent && (bridge?.isAttached ?? false)
    }

    var title: String {
        target.displayTitle(agentName: agent.displayName)
    }

    func stop() {
        bridge?.detach()
        sessionManager?.sessions.removeValue(forKey: agent.pid)
        onStop?()
    }
}
