import SwiftUI

/**
 solid-name: CodexSummarySectionView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays a Codex agent's directory, duration, token usage, model and context usage.
 */
struct CodexSummarySectionView: View {
    let agent: AgentInfo

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 4) {
            GridRow {
                AgentSummaryLeadingColumn(agent: agent, showsLines: false)

                VStack(alignment: .trailing, spacing: 4) {
                    Text("\((agent.tokensUsed ?? 0).formatted(.number.notation(.compactName))) tok")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.orange)
                    Text(agent.model)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .gridColumnAlignment(.trailing)
            }

            if agent.contextPercent > 0 {
                GridRow {
                    AgentContextProgressBar(agent: agent)
                        .gridCellColumns(2)
                }
            }
        }
    }
}
