import SwiftUI

/**
 solid-name: SubagentLogScreen
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays the log viewer of an agent or subagent log target with a sticky header in window mode.
 */
struct SubagentLogScreen: View {
    let agent: AgentInfo
    let target: LogTarget
    let settings: AppSettings
    let sessionManager: SessionManager?
    let logViewerMaker: LogViewerViewModelMaking
    let onStop: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        LogViewerView(
            agent: agent,
            target: target,
            settings: settings,
            sessionManager: sessionManager,
            stickyHeader: settings.displayMode == .window,
            onStop: onStop,
            urlOpener: WorkspaceURLOpener(),
            vm: logViewerMaker.makeViewModel(agent: agent, target: target),
            onDismiss: onDismiss
        )
    }
}
