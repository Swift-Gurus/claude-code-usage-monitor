import SwiftUI

/**
 solid-name: SubagentChildSectionView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays the subagent list of an agent, loads and polls its data, and reports the tapped subagent.
 */
struct SubagentChildSectionView<VM: SubagentDetailState & SubagentDetailActions>: View {
    let vm: VM
    let settings: AppSettings
    let onSelect: (SubagentInfo) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SubagentChildHeaderView(
                subagents: vm.subagents,
                budgetLabel: settings.subagentContextBudget.label
            )

            if vm.subagents.isEmpty {
                Text("No subagents recorded for this session")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.vertical, 8)
            } else {
                SubagentRowsScrollView(
                    rows: vm.sortedSubagents(by: settings.subagentSortOrder),
                    settings: settings,
                    onSelect: onSelect
                )
            }
        }
        .task {
            await vm.load()
            await vm.startPolling()
        }
    }
}
