import SwiftUI

/**
 solid-name: LogViewerView
 solid-category: screen
 solid-stack: [swiftui]
 solid-description: Displays Claude Code session logs and enables interaction with the active session.
 */
struct LogViewerView<VM: LogViewerState & LogViewerActions>: View {
    let agent: AgentInfo
    let target: LogTarget
    let settings: AppSettings
    let sessionManager: SessionManager?
    let stickyHeader: Bool
    let onStop: (() -> Void)?
    let urlOpener: URLOpening
    let onDismiss: () -> Void

    @State private var vm: VM
    @State private var ui = LogViewerUIState()

    var body: some View {
        LogViewerScreenLayout(
            sections: LogViewerSections(
                vm: vm,
                session: LogViewerSessionContext(agent: agent, target: target, sessionManager: sessionManager, onStop: onStop),
                settings: settings,
                urlOpener: urlOpener,
                onDismiss: onDismiss,
                ui: $ui
            ),
            stickyHeader: stickyHeader
        )
    }

    init(
        agent: AgentInfo,
        target: LogTarget,
        settings: AppSettings,
        sessionManager: SessionManager?,
        stickyHeader: Bool,
        onStop: (() -> Void)?,
        urlOpener: URLOpening,
        vm: VM,
        onDismiss: @escaping () -> Void
    ) {
        self.agent = agent
        self.target = target
        self.settings = settings
        self.sessionManager = sessionManager
        self.stickyHeader = stickyHeader
        self.onStop = onStop
        self.urlOpener = urlOpener
        self.onDismiss = onDismiss
        _vm = State(initialValue: vm)
    }
}

#Preview {
    LogViewerView(
        agent: AgentInfo(
            pid: 1,
            model: "Sonnet",
            agentName: "Preview Session",
            contextPercent: 0,
            contextWindow: 200_000,
            cost: 0,
            linesAdded: 0,
            linesRemoved: 0,
            workingDir: "/tmp",
            sessionID: "preview",
            durationMs: 0,
            apiDurationMs: 0,
            updatedAt: 0,
            cpuUsage: 0,
            isIdle: false,
            source: .cli
        ),
        target: .parent,
        settings: AppSettings(),
        sessionManager: nil,
        stickyHeader: false,
        onStop: nil,
        urlOpener: WorkspaceURLOpener(),
        vm: PreviewLogViewerVM()
    ) {}
}
