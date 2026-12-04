import SwiftUI

/**
 solid-name: SubagentDetailView
 solid-category: screen
 solid-stack: [swiftui]
 solid-description: Displays subagent session information and enables navigation to subagent logs.
 */
struct SubagentDetailView<VM: SubagentDetailState & SubagentDetailActions>: View {
    let agent: AgentInfo
    let agentTracker: AgentTracker
    let settings: AppSettings
    let sessionManager: SessionManager?
    let logViewerMaker: LogViewerViewModelMaking
    let onDismiss: () -> Void

    @State private var vm: VM
    @State private var logTarget: LogTarget?

    var body: some View {
        if let target = logTarget {
            SubagentLogScreen(
                agent: agent,
                target: target,
                settings: settings,
                sessionManager: sessionManager,
                logViewerMaker: logViewerMaker,
                onStop: onDismiss
            ) { logTarget = nil }
        } else {
            SubagentSessionScreen(
                agent: agent,
                settings: settings,
                vm: vm,
                onDismiss: onDismiss,
                onOpenLogs: { logTarget = .parent },
                onSelect: { logTarget = vm.logTarget(for: $0) }
            )
        }
    }

    init(
        agent: AgentInfo,
        agentTracker: AgentTracker,
        settings: AppSettings,
        sessionManager: SessionManager?,
        logViewerMaker: LogViewerViewModelMaking,
        vm: VM,
        onDismiss: @escaping () -> Void
    ) {
        self.agent = agent
        self.agentTracker = agentTracker
        self.settings = settings
        self.sessionManager = sessionManager
        self.logViewerMaker = logViewerMaker
        self.onDismiss = onDismiss
        _vm = State(initialValue: vm)
    }
}
