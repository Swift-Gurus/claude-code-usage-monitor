import SwiftUI

/**
 solid-name: SubagentSessionScreen
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays an agent's summary and subagent list inside the session detail screen and reports log and subagent selection.
 */
struct SubagentSessionScreen<VM: SubagentDetailState & SubagentDetailActions>: View {
    let agent: AgentInfo
    let settings: AppSettings
    let vm: VM
    let onDismiss: () -> Void
    let onOpenLogs: () -> Void
    let onSelect: (SubagentInfo) -> Void

    var body: some View {
        SessionDetailView(
            title: agent.displayName,
            settings: settings,
            openFileHelp: "View session logs",
            onDismiss: onDismiss,
            onOpenFile: agent.sessionID.isEmpty ? nil : onOpenLogs,
            summarySection: { summarySection },
            childSection: {
                Group {
                    Divider()
                    SubagentChildSectionView(vm: vm, settings: settings, onSelect: onSelect)
                }
            },
            logSection: { EmptyView() }
        )
    }

    @ViewBuilder private var summarySection: some View {
        if agent.source == .codex {
            CodexSummarySectionView(agent: agent)
        } else {
            ClaudeSummarySectionView(agent: agent, subagents: vm.subagents, parentTools: vm.parentTools)
        }
    }
}
